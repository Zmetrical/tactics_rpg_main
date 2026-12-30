"""River Valley room kinds (owner 2026-12-31: "do all", the Fields rooms' quality). Towns on the water: quays, canals, bridges and
stilt houses, built as the village scenes are; the camps are landmarks of the river. Water lies at 3 (c_pc_water3, its surface at
level 4, as the Pond Green): quays at 4 stand just over it, boats and lilies at 4. Run: python tools/scenes/river_kinds.py [name...]"""
import sys

from kinds_common import (plan, make, zones, level, box, house, piece, wares, hung, wall_ring, stakes, finish_town, path, fixed,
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


@plan("river_junction_1", R, "junction", "The Mill Bridge")
def mill_bridge(H, name, s):
    """Where the roads meet, the river runs east-west through the town and the road crosses it on the old stone bridge; the mill's
    great wheel turns against the north bank beside it, the houses crowd both banks down to the water on their quays, boats tied
    below. Tiers: the river (3), the quays (4), the south town (6), the north town (7-9)."""
    def rule(x, z):
        if 8.5 <= z <= 11.5:
            return WET
        if z > 11.5:
            return 4 if z < 13.5 else 6
        return 4 if z > 6.5 else 7 if z > 3.5 else 9
    zones(H, name, rule, 0.9)
    path(H, [(11, 20), (11, 14), (11, 6), (11, 0)], [6, 5, 5, 9])
    level(H, box(10, 8, 12, 12), 5, Blocks.STONE)                      # the bridge over the river
    wet = water(H, name, [c for c in box(0, 9, 22, 11) if not 10 <= c[0] <= 12])
    quays = {c for c in H.h if H.h[c] == 4}
    for c in quays:
        H.skin[c] = Blocks.STONE
    rails(H, quays | set(box(10, 8, 12, 12)), wet)
    fixed(H, "c_mw_wheel", 15, 9, 0, lv=WET)
    piece(H, "c_mw_hut", 15, 6, 1)
    for model, x, z, yaw in (("c_house_tall", 5, 6, 0), ("c_house_shop", 19, 6, 0), ("c_house_cot", 5, 2, 0), ("c_house_low", 19, 2, 0),
                             ("c_house_shop", 5, 14, 2), ("c_house_cot", 16, 14, 2), ("c_house_low", 20, 15, 2), ("c_house_tall", 3, 18, 1),
                             ("c_house_cot", 17, 18, 2)):
        house(H, model, x, z, yaw)
    boats(H, [(3, 10, 1), (7, 9, 1), (19, 11, 1)])
    hung(H, [("c_vb_bunting", 9, 13, 1)])
    wares(H, [("c_cart", 13, 16, 1), ("c_f_casks", 9, 7, 0), ("c_f_sacks", 13, 7, 0), ("c_f_crates", 2, 12, 0), ("c_well", 8, 16, 0),
              ("c_washing", 21, 12, 0), ("c_woodstack", 13, 3, 0), ("c_stall_bread", 8, 4, 1), ("c_hives", 21, 19, 0)])
    finish_town(H, name, TREES, {c for c in H.h if H.h[c] >= 7 or c[1] >= 19}, {c for c in H.h if H.h[c] == 6 and c[0] >= 13})
    H.arena = (11, 16)


@plan("river_junction_2", R, "junction", "The Canal Street")
def canal_street(H, name, s):
    """The roads meet on the canal street: two canals run north-south either side of the road, the houses stand along them with
    their doors on the water, little bridges cross to them, boats tied at every step; the street climbs a lock at its north end.
    Tiers: the canals (3), the street and its banks (5), the lock head (8), the back gardens (6-7)."""
    def rule(x, z):
        if 6.5 <= x <= 8.5 or 13.5 <= x <= 15.5:
            return WET
        return 6 if x < 6.5 or x > 15.5 else 5
    zones(H, name, rule, 0.3)
    path(H, [(11, 20), (11, 6), (11, 2), (11, 0)], [5, 5, 8, 8])
    canal = [c for c in H.h if (7 <= c[0] <= 8 or 14 <= c[0] <= 15) and c[1] >= 4 and c not in H.way and c not in H.verge]
    wet = water(H, name, canal, lilies=6, reeds=False)
    level(H, box(0, 0, 22, 3), 8)
    for c in H.h:
        if 9 <= c[0] <= 13 and 4 <= c[1] <= 20:
            H.skin[c] = Blocks.STONE
    for z in (8, 15):                                                  # the little bridges over the canals
        for x in (7, 8, 14, 15):
            H.h[(x, z)], H.skin[(x, z)] = 5, Blocks.STONE
    wet -= {(x, z) for z in (8, 15) for x in (7, 8, 14, 15)}
    H.water = [(sorted(wet), "c_pc_water%d" % WET)]
    rails(H, {c for c in H.h if H.h[c] in (5, 6)}, wet)
    for model, x, z, yaw in (("c_house_tall", 4, 6, 1), ("c_house_shop", 4, 11, 1), ("c_house_cot", 4, 16, 1), ("c_house_low", 18, 6, 3),
                             ("c_house_tall", 18, 12, 3), ("c_house_shop", 18, 17, 3), ("c_house_cot", 5, 1, 0), ("c_house_low", 17, 1, 0)):
        house(H, model, x, z, yaw)
    boats(H, [(7, 11, 0), (15, 5, 0), (14, 18, 0), (8, 19, 0)])
    hung(H, [("c_vb_bunting", 11, 10, 0), ("c_vb_bunting", 11, 16, 0)])
    wares(H, [("c_stall_bread", 10, 12, 1), ("c_f_casks", 12, 7, 0), ("c_cart", 12, 17, 1), ("c_f_crates", 10, 5, 0), ("c_well", 2, 2, 0),
              ("c_washing", 1, 9, 0), ("c_hives", 21, 9, 0), ("c_woodstack", 21, 19, 0)])
    finish_town(H, name, TREES, {c for c in H.h if H.h[c] >= 8 or c[0] in (0, 22)}, {c for c in H.h if H.h[c] == 6 and (c[0] <= 1 or c[0] >= 21)})
    H.arena = (11, 13)


@plan("river_shop_1", R, "shop", "The Quay Market")
def quay_market(H, name, s):
    """Market day on the river quay: the river runs down the west, the stone quay along it is crowded with stalls and goods off the
    boats, a timber crane swings bales ashore, the merchants' houses and the warehouse stand behind; the road comes along the quay
    and climbs past the houses. Tiers: the river (3), the quay (4), the town (7), the bluff (10)."""
    def rule(x, z):
        if x < 4.5:
            return WET
        if x < 10.5:
            return 4
        return 10 if x > 18.5 and z < 9 else 7
    zones(H, name, rule, 0.8)
    path(H, [(11, 20), (11, 17), (8, 15), (8, 6), (11, 4), (11, 0)], [5, 5, 4, 4, 6, 8])
    wet = water(H, name, [c for c in H.h if c[0] <= 4])
    quay = {c for c in H.h if H.h[c] == 4}
    for c in quay:
        H.skin[c] = Blocks.STONE
    rails(H, quay, wet)
    fixed(H, "c_rh_crane", 6, 4, 1, lv=4)
    block_rect(H, 5, 3, 7, 5)
    for model, x, z, yaw in (("c_house_shop", 13, 7, 3), ("c_house_tall", 13, 12, 3), ("c_house_smith", 17, 14, 3), ("c_house_low", 13, 17, 2),
                             ("c_house_cot", 20, 18, 2), ("c_house_cot", 15, 2, 0)):
        house(H, model, x, z, yaw)
    piece(H, "c_vb_barn", 19, 5, 2, 0)
    boats(H, [(2, 6, 0), (3, 11, 0), (2, 16, 0), (1, 2, 0)])
    hung(H, [("c_vb_bunting", 6, 9, 0), ("c_vb_bunting", 6, 14, 0)])
    wares(H, [("c_stall_bread", 6, 8, 1), ("c_stall_cloth", 6, 11, 1), ("c_stall_bread", 6, 13, 1), ("c_stall_cloth", 9, 17, 2),
              ("c_f_crates", 5, 7, 0), ("c_f_casks", 5, 15, 0), ("c_f_sacks", 9, 3, 0), ("c_cart", 10, 11, 0), ("c_f_goods", 5, 17, 0),
              ("c_well", 16, 9, 0), ("c_f_anvil", 16, 16, 0), ("c_woodstack", 21, 11, 0)])
    s.interact += [("trader", (7, 10)), ("recruiter", (10, 14))]
    finish_town(H, name, TREES, {c for c in H.h if H.h[c] >= 10 or (H.h[c] == 7 and c[0] >= 21)}, {c for c in H.h if H.h[c] == 7 and c[1] >= 19})
    H.arena = (9, 9)


@plan("river_shop_2", R, "shop", "The Fish Market")
def fish_market(H, name, s):
    """The fishers' market on the lagoon: the fishers' houses stand on stilts out in the water east of the road, their nets hung on
    poles, the market's stalls along the boardwalk quay where the boats come in; the town and its gardens rise on the west bank.
    Tiers: the lagoon (3), the quay (4), the town (6-8)."""
    def rule(x, z):
        if x > 13.5 and 3 < z < 18:
            return WET
        if x > 12.5:
            return 4
        return 8 if x < 5.5 and z < 9 else 6
    zones(H, name, rule, 1.2)
    path(H, [(11, 20), (11, 0)], [5, 7])
    wet = water(H, name, [c for c in H.h if H.h[c] == WET])
    quay = {c for c in H.h if H.h[c] == 4}
    for c in quay:
        H.skin[c] = Blocks.WOOD
    rails(H, quay, wet)
    for x, z, yaw in ((17, 6, 3), (19, 11, 3), (17, 15, 3)):
        fixed(H, "c_sh_hut", x, z, yaw, lv=WET)
        block_rect(H, x - 1, z - 1, x + 1, z + 1)
    for x, z, yaw in ((15, 9, 1), (21, 8, 1), (15, 13, 1), (21, 15, 0)):
        fixed(H, "c_sh_pile", x, z, yaw, lv=WET)
    for x, z, yaw in ((13, 8, 1), (13, 14, 1), (14, 18, 0)):
        if free(H, (x, z)):
            fixed(H, "c_sh_nets", x, z, yaw)
    for model, x, z, yaw in (("c_house_shop", 3, 3, 0), ("c_house_tall", 7, 3, 0), ("c_house_cot", 3, 12, 1), ("c_house_low", 7, 17, 2),
                             ("c_house_cot", 3, 18, 2)):
        house(H, model, x, z, yaw)
    boats(H, [(15, 5, 1), (20, 4, 0), (16, 17, 1), (21, 12, 0)])
    hung(H, [("c_vb_bunting", 12, 10, 1)])
    wares(H, [("c_stall_bread", 13, 10, 3), ("c_stall_cloth", 13, 12, 3), ("c_stall_bread", 13, 5, 3), ("c_f_casks", 14, 3, 0),
              ("c_f_crates", 13, 17, 0), ("c_f_rack", 9, 9, 1), ("c_cart", 8, 12, 0), ("c_well", 7, 9, 0), ("c_washing", 1, 8, 0),
              ("c_woodstack", 8, 6, 0), ("c_hives", 1, 15, 0)])
    s.interact += [("trader", (12, 11)), ("recruiter", (9, 14))]
    finish_town(H, name, TREES, {c for c in H.h if H.h[c] == 8 or c[0] <= 1}, {c for c in H.h if H.h[c] == 6 and c[0] <= 8 and 6 <= c[1] <= 15})
    H.arena = (10, 15)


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
