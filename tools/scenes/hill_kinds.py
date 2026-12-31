"""Ruined Hill room kinds (owner 2026-12-31: "do all", the quality of the Fields rooms). The towns are hill towns built in and out
of the ruins, as the village scenes are built; the camps are landmarks of the ruins. Run: python tools/scenes/hill_kinds.py [name...]"""
import sys

from kinds_common import (plan, make, zones, level, box, house, piece, wares, hung, wall_ring, stakes, finish_town, path, fixed, gs_all, bunting, FR,
                          grove, crops, tufts, free, stair, block_rect, M, Blocks, PLANS)

R = "ruined_hill"
RUIN = ("c_dam_rubble", "c_scree_a", "c_boulder_a", "c_scree_b")
PINES = ("cliff_pine", "c_tree_young", "cliff_pine", "c_tree_dead")


def rubble(H, name, cells, every=4):
    grove(H, name, cells, every, RUIN, "rb")


FR.SIZES["hill_junction_1"] = (26, 26)   # owner 2026-12-31: towns at game scale on a village-size map, two red-roof houses


@plan("hill_junction_1", R, "junction", "The Gate Town")
def gate_town(H, name, s):
    """Where the roads meet, the old castle's gate still spans the road between two broken towers; the curtain wall is half gone. The
    townsfolk built inside the bailey out of its stone: the shop on the bailey's west terrace facing the street, the keep's stump
    above it, the well and the cut stone in the east bailey; a cottage outside the wall by the south lane. Tiers: the south lane
    (4), the wall walk (11), the bailey (7), the east rise (9), the keep hill (12)."""
    def rule(x, z):
        if 15 <= z <= 16.5:
            return 11                                                  # the curtain
        if z > 16.5:
            return 4 if z >= 19 else 5
        if x < 8 and z < 8:
            return 12                                                  # the keep hill
        return 9 if x > 14 and z < 7 else 7
    zones(H, name, rule, 0.8)
    path(H, [(13, 25), (13, 18), (13, 12), (17, 12), (17, 7), (13, 7), (13, 0)], [4, 6, 7, 7, 9, 9, 12])
    curtain = [c for c in box(0, 15, 25, 16) if c not in H.way and c not in H.verge]
    for c in curtain:
        H.h[c], H.skin[c] = (11 if M.hsh(name, "cw", c[0] // 3) % 3 else 7), Blocks.STONE   # half the curtain fallen to the bailey
    H.earth = set(curtain)
    fixed(H, "c_rh_gate", 13, 16, 0)
    piece(H, "c_rh_tower", 8, 16, 1)
    piece(H, "c_rh_tower", 18, 16, 1)
    piece(H, "c_rh_stump", 23, 16, 1)
    piece(H, "c_rh_keep", 4, 4, 2)
    piece(H, "c_rh_fallen", 2, 20, 1, 2)
    stair(H, (10, 10), (10, 6), (8, 6))
    gs_all(H, [
        ("c_gs_house_shop", 6, 12, 3, 7), ("c_gs_cottage", 17, 21, 1, 4),         # the shop faces the street; the cottage the lane
        ("c_gs_well", 21, 11, 0, 7), ("c_gs_blocks", 15, 10, 0, None), ("c_gs_crates", 10, 13, 0, 7),
        ("c_gs_logs", 23, 4, 0, 9), ("c_gs_washing", 2, 12, 1, 7),
        ("c_gs_casks", 10, 20, 0, 4), ("c_gs_hives", 6, 24, 0, 4), ("c_gs_sacks", 20, 5, 0, 9),
    ])
    hung(H, [("c_hk_banner", 12, 17, 2), ("c_hk_banner", 14, 17, 2)])
    rubble(H, name, {c for c in curtain if free(H, c)}, 3)
    finish_town(H, name, PINES, {c for c in H.h if H.h[c] >= 12 and c[0] < 8}, {c for c in H.h if H.h[c] <= 5 and 15 <= c[0] <= 16}, every=4)
    H.boulders = False                                                 # the rubble is its stone; loose boulders sealed the corners
    H.arena = (19, 9)


FR.SIZES["hill_junction_2"] = (26, 26)


@plan("hill_junction_2", R, "junction", "The Bell Nave")
def bell_nave(H, name, s):
    """The roads meet in the abbey's ruined nave: the road runs up the old aisle between the two arcades still standing, past the
    great bell that fell from the tower and lies on its side in the crossing; the shop stands on the east terrace facing the nave,
    a tall house on the west bank above it; the north choir is a pine-grown knoll. Tiers: the south lane (4), the east terrace
    (6), the nave floor (7), the choir knolls (8, 12), the west bank (11)."""
    def rule(x, z):
        if z >= 20:
            return 4
        if x < 8.5:
            return 12 if z < 4 else 11
        if x > 17.5:
            return 8 if z < 4 else 6
        return 7
    zones(H, name, rule, 0.9)
    path(H, [(13, 25), (13, 19), (13, 3), (13, 0)], [4, 7, 7, 10])
    level(H, box(9, 3, 17, 18), 7, Blocks.STONE)                       # the nave floor
    for x in (10, 16):
        fixed(H, "c_rh_nave", x, 3, 0)                                 # the two arcades, running south from their north piers
        block_rect(H, x, 3, x, 10)
    piece(H, "c_rh_greatbell", 15, 15, 1)
    piece(H, "c_rh_stump", 4, 16, 1)                                   # the tower that dropped it
    stair(H, (10, 12), (6, 12))
    gs_all(H, [
        ("c_gs_house_shop", 21, 10, 1, 6), ("c_gs_house_tall", 4, 7, 3, 11),     # doors to the nave
        ("c_gs_table", 20, 15, 0, 6), ("c_gs_brazier", 11, 8, 0, 7), ("c_gs_casks", 10, 18, 0, 7), ("c_gs_blocks", 10, 13, 0, 7),
        ("c_gs_washing", 21, 17, 0, 6), ("c_gs_well", 6, 22, 0, 4), ("c_gs_hives", 23, 14, 0, 6), ("c_gs_logs", 21, 22, 0, 4),
    ])
    rubble(H, name, {c for c in H.h if 9 <= c[0] <= 12 and 3 <= c[1] <= 18 and free(H, c)}, 5)
    finish_town(H, name, PINES, {c for c in H.h if c[1] < 4 and H.h[c] in (8, 12)}, {c for c in H.h if H.h[c] == 4 and c[0] >= 17}, every=4)
    H.boulders = False
    H.arena = (14, 9)


FR.SIZES["hill_shop_1"] = (26, 26)


@plan("hill_shop_1", R, "shop", "The Robbers' Market")
def robbers_market(H, name, s):
    """Market day in the stone-robbers' town: the old keep stands half-eaten on its crag with a treadwheel crane still at work on it,
    the cut blocks stacked below; the stalls fill the yard, the robbers' shop and their smithy, built of the keep's own stone, on
    the west terrace facing the street. Tiers: the south lane (4), the market yard (6), the west terrace (9), the keep crag (11)."""
    def rule(x, z):
        if z >= 20:
            return 4
        if x > 14.5 and z < 13:
            return 11                                                  # the keep crag
        if x < 12 and z < 13 or x < 9 and z < 15:
            return 9
        return 6
    zones(H, name, rule, 1.0)
    path(H, [(13, 25), (13, 21), (8, 18), (8, 14), (13, 12), (13, 0)], [4, 4, 6, 6, 6, 11])
    level(H, box(9, 13, 19, 19), 6, Blocks.STONE)                      # the market yard
    piece(H, "c_rh_keep", 21, 6, 2)
    fixed(H, "c_rh_crane", 18, 11, 3, lv=6)
    block_rect(H, 17, 10, 19, 12)
    for x, z in ((19, 4), (19, 5)):
        fixed(H, "c_rh_scaffold", x, z, 3)
    gs_all(H, [
        ("c_gs_house_shop", 4, 11, 3, 9), ("c_gs_house_smith", 4, 4, 3, 9),     # doors to the street
        ("c_gs_stall", 11, 16, 0, 6), ("c_gs_stall_cloth", 17, 16, 0, 6), ("c_gs_well", 15, 19, 0, 6),
        ("c_gs_blocks", 22, 15, 0, 6), ("c_gs_crates", 21, 18, 0, 6), ("c_gs_anvil", 9, 7, 0, 9),
        ("c_gs_logs", 22, 22, 0, 4), ("c_gs_cart", 4, 22, 0, 4),
    ])
    bunting(H, 8, 16, 0)
    s.interact += [("trader", (12, 18)), ("recruiter", (18, 15))]
    rubble(H, name, {c for c in H.h if H.h[c] == 11 and c[0] >= 23 and free(H, c)}, 3)
    finish_town(H, name, PINES, {c for c in H.h if H.h[c] >= 9 and (c[0] < 2 or c[1] < 2)}, {c for c in H.h if H.h[c] == 4}, every=4)
    H.boulders = False
    H.arena = (13, 16)


FR.SIZES["hill_shop_2"] = (26, 26)


@plan("hill_shop_2", R, "shop", "The Cloister Market")
def cloister_market(H, name, s):
    """The fair is held in the abbey's roofless cloister: the stalls stand in the garth under the surviving arcade bays round it, the
    church's ruined tower to the north-west; the shop and a cottage face the street on the south lane outside the ranges. The road
    comes in through the south range and out through the north. Tiers: the lane (5), the garth and the outer ground (6), the
    ranges (7), the church hill (8)."""
    def rule(x, z):
        if z >= 20.5:
            return 5
        if 4.5 <= x <= 21.5 and 5.5 <= z <= 18.5:
            return 7 if (x < 7 or x > 19 or z < 8 or z > 16) else 6
        if z < 5.5 and x < 10:
            return 8
        return 6
    zones(H, name, rule, 0.4)
    path(H, [(13, 25), (13, 0)], [5, 8])
    garth = box(7, 8, 19, 16)
    level(H, garth, 6, Blocks.STONE)
    ranges = [c for c in box(5, 6, 21, 18) if c not in garth]
    level(H, ranges, 7, Blocks.STONE)                                  # the walks, a step up from the garth
    H.earth = set(ranges)
    for x in range(7, 20):
        if not 12 <= x <= 14:
            fixed(H, "c_cm_arcade", x, 8, 2, lv=6)                     # the north walk, its bays facing the garth
            fixed(H, "c_cm_arcade", x, 16, 0, lv=6)
    for z in range(9, 16):
        fixed(H, "c_cm_arcade", 7, z, 1, lv=6)
        fixed(H, "c_cm_arcade", 19, z, 3, lv=6)
    piece(H, "c_rh_tower", 4, 2, 1)
    gs_all(H, [
        ("c_gs_house_shop", 7, 23, 3, 5), ("c_gs_cottage", 19, 23, 1, 5),       # both face the street on the lane
        ("c_gs_stall", 9, 10, 0, 6), ("c_gs_stall_cloth", 9, 14, 0, 6), ("c_gs_stall", 17, 10, 0, 6), ("c_gs_stall_cloth", 17, 14, 0, 6),
        ("c_gs_cart", 23, 12, 0, 6), ("c_gs_logs", 23, 3, 0, 6), ("c_gs_hives", 2, 17, 0, 6),
    ])
    bunting(H, 13, 12, 0)
    s.interact += [("trader", (11, 11)), ("recruiter", (15, 13))]
    finish_town(H, name, PINES, {c for c in H.h if H.h[c] == 8 and c[0] < 10 or c[0] >= 23 and H.h[c] == 6}, {c for c in H.h if H.h[c] == 5 and c[0] >= 22}, every=4)
    H.boulders = False
    H.arena = (13, 13)


@plan("hill_campfire_1", R, "campfire", "The Broken Towers")
def broken_towers(H, name, s):
    """Travellers camp in the shelter of a castle's last two towers, one standing hollow, one a stump, on a ruined platform with its
    curtain fallen to steps of rubble: the fire in the lee of the towers, bedrolls and a hide tent, the cart pulled up. Dead trees
    and pines on the slopes. Tiers: the slopes (4-6), the platform (8), the curtain stubs (11)."""
    def rule(x, z):
        if 4 <= x <= 18 and 4 <= z <= 15:
            return 8
        return 4 if z >= 16 else 6
    zones(H, name, rule, 1.6)
    path(H, [(11, 20), (11, 16), (11, 4), (11, 0)], [4, 8, 8, 6])
    rim = [c for c in box(4, 4, 18, 15) if c[0] in (4, 18) or c[1] in (4, 15)]
    wall_ring(H, [c for c in rim if M.hsh(name, "rim", c[0] // 2, c[1] // 2) % 3 == 0], 11, gaps=set(H.way) | set(H.verge))
    piece(H, "c_rh_tower", 7, 7, 1)
    piece(H, "c_rh_stump", 15, 7, 1)
    piece(H, "c_rh_fallen", 16, 12, 1, 1)
    wares(H, [("c_wt_ashes", 9, 9, 0), ("c_t_hidetent", 7, 11, 1), ("c_gq_tent", 14, 10, 3), ("c_cart", 13, 13, 1), ("c_woodstack", 9, 6, 0),
              ("c_f_sacks", 13, 6, 0), ("c_bh_hay", 6, 13, 0), ("c_brazier", 12, 11, 0)])
    s.interact.append(("shrine", (9, 11)))
    rubble(H, name, {c for c in H.h if free(H, c) and H.h[c] >= 8}, 6)
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] <= 6}, 6, PINES, "sl")
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", ("c_fern", "c_wf_ferns", "c_flowers_a"))
    H.arena = (11, 12)


@plan("hill_campfire_2", R, "campfire", "The Ring Hill")
def ring_hill(H, name, s):
    """An old hill fort: three grassed rings climb to a summit where the stump of its watch tower stands, and travellers make camp in
    the lee of it. The road cuts straight through the rings in a holloway, over the summit and down. Tiers: the outer ditch (4), the
    rings (7, 10), the summit (12)."""
    def rule(x, z):
        r = ((x - 11) ** 2 + ((z - 10) * 1.1) ** 2) ** 0.5
        return 12 if r < 4.5 else 10 if r < 7 else 7 if r < 9.5 else 4
    zones(H, name, rule, 1.2)
    path(H, [(11, 20), (11, 12), (11, 8), (11, 0)], [4, 12, 12, 5])
    piece(H, "c_rh_stump", 8, 9, 1)
    for c in sorted(H.h):
        lv = H.h[c]
        if lv in (7, 10) and free(H, c) and any(H.h.get((c[0] + dx, c[1] + dz), lv) < lv - 2 for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            if M.hsh(name, "rg", *c) % 9 == 0:
                fixed(H, "c_cm_wall", *c, 0 if abs(c[1] - 10) > abs(c[0] - 11) else 1)   # the rings' dry-stone revetment, broken
    wares(H, [("c_wt_ashes", 13, 10, 0), ("c_t_hidetent", 14, 8, 3), ("c_gq_tent", 14, 12, 0), ("c_woodstack", 9, 12, 0), ("c_f_sacks", 13, 7, 0),
              ("c_cart", 16, 10, 1)])
    s.interact.append(("shrine", (13, 12)))
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] == 4}, 5, PINES, "dt")
    rubble(H, name, {c for c in H.h if free(H, c) and H.h[c] >= 10}, 6)
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", ("c_fern", "c_flowers_b", "c_flowers_a"))
    H.arena = (11, 11)


@plan("hill_rival_1", R, "rival_camp", "The Taken Keep")
def taken_keep(H, name, s):
    """The rival holds the ruined keep on its motte: banners on its broken top, the bailey ringed with new stakes on the old wall line,
    tents and fires and racks in the bailey, the gate towers at each end where the road passes through. Tiers: the outside (4), the
    bailey (6), the wall (9), the motte (11)."""
    def rule(x, z):
        if 2 <= x <= 20 and 2 <= z <= 18:
            r = ((x - 16) ** 2 + (z - 6) ** 2) ** 0.5
            return 11 if r < 4 else 9 if (x < 3.5 or x > 18.5 or z < 3.5 or z > 16.5) else 6
        return 4
    zones(H, name, rule, 0.6)
    path(H, [(11, 20), (11, 17), (11, 3), (11, 0)], [4, 6, 6, 4])
    wall = [c for c in box(2, 2, 20, 18) if (c[0] in (2, 3, 19, 20) or c[1] in (2, 3, 17, 18)) and H.h[c] == 9]
    wall_ring(H, wall, 9)
    piece(H, "c_rh_keep", 16, 6, 2)
    piece(H, "c_rh_tower", 8, 17, 1)
    piece(H, "c_rh_stump", 14, 17, 1)
    stakes(H, [c for c in H.h if H.h[c] == 6 and any(H.h.get((c[0] + dx, c[1] + dz)) == 9 for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))],
           {c for c in H.h if H.h[c] == 6})
    hung(H, [("c_hk_banner", 10, 16, 2), ("c_hk_banner", 12, 16, 2), ("c_hk_banner", 13, 6, 3), ("c_hk_banner", 10, 4, 0)])
    wares(H, [("c_gq_tent", 5, 6, 1), ("c_t_hidetent", 6, 12, 1), ("c_gq_tent", 14, 13, 3), ("c_gq_tent", 8, 9, 0), ("c_wt_ashes", 9, 13, 0),
              ("c_f_rack", 5, 15, 1), ("c_f_rack", 16, 11, 3), ("c_cart", 17, 14, 1), ("c_f_crates", 13, 10, 0), ("c_woodstack", 6, 4, 0),
              ("c_brazier", 13, 15, 0), ("c_f_casks", 5, 9, 0)])
    rubble(H, name, {c for c in H.h if free(H, c) and H.h[c] >= 9}, 4)
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] == 4}, 3, PINES, "out")
    tufts(H, name, {c for c in H.h if free(H, c)}, 4, "garden", ("c_fern", "c_wf_ferns"))
    H.arena = (10, 10)


@plan("hill_rival_2", R, "rival_camp", "The Siege Lines")
def siege_lines(H, name, s):
    """The rival is besieging what is left of a hill town's wall: the great wall runs across the north with a breach where the road
    goes through, scaffolds up its face; an earth ramp climbs to the breach; the rival's camp fills the south inside a ring of
    stakes, tents and banners and carts, the siege crane by the ramp. Tiers: the camp (5), the ramp (5-9), the wall (14), the town
    beyond (9)."""
    def rule(x, z):
        if 6 <= z <= 7.5:
            return 14                                                  # the wall
        if z < 6:
            return 9
        return 5
    zones(H, name, rule, 0.5)
    path(H, [(11, 20), (11, 12), (11, 6), (11, 0)], [5, 5, 9, 9])
    for c in box(0, 6, 22, 7):
        if c not in H.way and c not in H.verge:
            H.h[c], H.skin[c] = (14 if M.hsh(name, "wt", c[0] // 2) % 4 else 11), Blocks.STONE
    H.earth = set(box(0, 6, 22, 7))
    for x in (4, 7, 15, 18):
        fixed(H, "c_rh_scaffold", x, 8, 0)
    piece(H, "c_rh_tower", 2, 6, 1)
    piece(H, "c_rh_tower", 20, 6, 1)
    fixed(H, "c_rh_crane", 15, 11, 1, lv=5)
    block_rect(H, 14, 10, 16, 12)
    camp = {c for c in box(2, 10, 20, 19)}
    stakes(H, [c for c in camp if c[0] in (2, 20) or c[1] == 19], camp)
    hung(H, [("c_hk_banner", 9, 12, 2), ("c_hk_banner", 13, 12, 2), ("c_hk_banner", 4, 16, 1), ("c_hk_banner", 18, 16, 3)])
    wares(H, [("c_gq_tent", 5, 12, 1), ("c_t_hidetent", 6, 16, 1), ("c_gq_tent", 16, 15, 3), ("c_gq_tent", 8, 18, 0), ("c_wt_ashes", 8, 14, 0),
              ("c_f_rack", 13, 17, 0), ("c_cart", 18, 13, 1), ("c_q_blocks", 13, 9, 0), ("c_f_crates", 4, 10, 0), ("c_woodstack", 17, 18, 0),
              ("c_cw_stakes", 9, 9, 0), ("c_brazier", 14, 14, 0)])
    for model, x, z, yaw in (("c_house_cot", 4, 2, 0), ("c_house_low", 17, 2, 0)):
        house(H, model, x, z, yaw)
    rubble(H, name, {c for c in H.h if free(H, c) and (c[1] in (8, 9) or H.h[c] == 9)}, 3)
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] == 9}, 4, PINES, "town")
    tufts(H, name, {c for c in H.h if free(H, c)}, 4, "garden", ("c_fern", "c_wf_ferns"))
    H.arena = (11, 15)


if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(PLANS)):
        make(n)
