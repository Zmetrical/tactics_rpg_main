"""Ruined Hill room kinds (owner 2026-12-31: "do all", the quality of the Fields rooms). The towns are hill towns built in and out
of the ruins, as the village scenes are built; the camps are landmarks of the ruins. Run: python tools/scenes/hill_kinds.py [name...]"""
import sys

from kinds_common import (orchard, plan, make, zones, level, box, house, piece, wares, hung, wall_ring, stakes, finish_town, path, fixed, gs_all, bunting, FR,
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
        ("c_gs_casks", 10, 20, 0, 4), ("c_gs_sacks", 20, 5, 0, 9),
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
        ("c_gs_washing", 21, 17, 0, 6), ("c_gs_well", 6, 22, 0, 4), ("c_gs_logs", 21, 22, 0, 4),
    ])
    rubble(H, name, {c for c in H.h if 9 <= c[0] <= 12 and 3 <= c[1] <= 18 and free(H, c)}, 5)
    finish_town(H, name, PINES, {c for c in H.h if c[1] < 4 and H.h[c] in (8, 12)}, {c for c in H.h if H.h[c] == 4 and c[0] >= 17}, every=4)
    H.boulders = False
    H.arena = (14, 9)


FR.SIZES["hill_shop_1"] = (26, 26)


@plan("hill_shop_1", R, "shop", "The Robbers' Market")
def robbers_market(H, name, s):
    """The black market in the ruined keep (owner 2026-12-31 remake, from Pinterest: a market crowded inside a castle's broken
    curtain walls, stalls set under the arched bays, braziers lit, the shell of the keep over it). The old castle's courtyard
    stands on its mound, its walls broken into high and low stretches with arched bays the traders have taken for stalls; the
    keep's shell still stands on the east side. The road comes up from the south lane through a breach in the walls, crosses
    the courtyard market and leaves north through the ruined gateway. The robbers' shop is built into the west range; their
    smithy and a cottage stand on the lane below. Tiers: the south lane (4), the mound (6), the courtyard (8)."""
    def rule(x, z):
        if z >= 21:
            return 4
        if 5 <= x <= 20 and 5 <= z <= 19:
            return 8
        return 6
    zones(H, name, rule, 0.0)
    path(H, [(13, 25), (13, 20), (13, 6), (13, 0)], [4, 8, 8, 6])
    level(H, box(6, 6, 19, 18), 8, Blocks.STONE)                       # the courtyard
    for x, z, yaw in ((8, 5, 0), (17, 5, 2), (8, 19, 2), (17, 19, 0), (5, 9, 1), (5, 15, 3), (20, 16, 1)):
        fixed(H, "c_gs_ruinwall", x, z, yaw, lv=8)
        if yaw in (0, 2):
            block_rect(H, x - 2, z, x + 1, z)
        else:
            block_rect(H, x, z - 2, x, z + 1)
    piece(H, "c_rh_keep", 21, 8, 2)
    stair(H, (4, 21), (4, 18))                                        # up from the lane onto the mound
    stair(H, (22, 21), (22, 18))
    stair(H, (19, 12), (22, 12))                                      # out through the gaps in the walls
    stair(H, (6, 11), (3, 11))
    gs_all(H, GS_ROB)
    bunting(H, 13, 15, 0)
    s.interact += [("trader", (11, 12)), ("recruiter", (15, 9))]
    rubble(H, name, {c for c in H.h if H.h[c] == 6 and free(H, c) and (c[0] <= 3 or c[0] >= 22)}, 6)
    finish_town(H, name, PINES, {c for c in H.h if H.h[c] == 6 and (c[0] <= 2 or c[0] >= 23 or c[1] <= 2)}, {c for c in H.h if H.h[c] == 4 and c[0] <= 9}, every=3)
    H.boulders = False
    H.arena = (13, 12)


GS_ROB = [
    ("c_gs_house_shop", 9, 12, 3, 8), ("c_gs_house_smith", 17, 23, 1, 4), ("c_gs_cottage", 5, 24, 3, 4),   # doors to the road
    ("c_gs_stall", 8, 7, 0, 8), ("c_gs_stall_cloth", 17, 7, 0, 8), ("c_gs_stall", 17, 17, 2, 8),             # under the arches
    ("c_gs_stall_cloth", 8, 17, 2, 8), ("c_gs_brazier", 11, 9, 0, 8), ("c_gs_brazier", 15, 15, 0, 8),
    ("c_gs_casks", 16, 11, 0, 8), ("c_gs_lantern", 11, 16, 0, 8),
    ("c_gs_blocks", 23, 15, 0, 6), ("c_gs_cart", 9, 23, 0, 4),
]


FR.SIZES["hill_shop_2"] = (26, 26)


@plan("hill_shop_2", R, "shop", "The Cloister Market")
def cloister_market(H, name, s):
    """The fair in the cloister garth (owner 2026-12-31 remake, from Pinterest: an abbey church over its cloister, a market of
    stalls in the garth round the well, arcaded walks on four sides). The abbey church stands on its rise along the north, the
    cloister below it; the stalls fill the garth round the old well under the arcade bays. The road comes in from the south
    lane, runs up the east walk outside the arcade and leaves north past the church's east end and its graveyard; the shop and
    a cottage face the street on the lane. Tiers: the lane (5), the garth and the outer ground (6), the
    ranges (7), the church hill (8)."""
    def rule(x, z):
        if z >= 20.5:
            return 5
        if 3.5 <= x <= 22.5 and 4.5 <= z <= 19.5:
            return 7 if (x < 6 or x > 20 or z < 7 or z > 17) else 6
        if z < 4.5 and x < 12:
            return 8
        return 6
    zones(H, name, rule, 0.4)
    path(H, [(13, 25), (13, 21), (22, 20), (22, 5), (13, 5), (13, 0)], [5, 5, 6, 7, 8, 8])
    garth = box(6, 7, 20, 17)
    level(H, garth, 6, Blocks.STONE)
    ranges = [c for c in box(4, 5, 22, 19) if c not in garth and c not in H.way and c not in H.verge]
    level(H, ranges, 7, Blocks.STONE)                                  # the walks, a step up from the garth
    H.earth = set(ranges)
    for x in range(6, 21):
        if not 12 <= x <= 14:
            fixed(H, "c_gs_arcade", x, 7, 2, lv=6)                     # the north walk, its bays facing the garth
            fixed(H, "c_gs_arcade", x, 17, 0, lv=6)
    for z in range(8, 17):
        fixed(H, "c_gs_arcade", 6, z, 1, lv=6)
        fixed(H, "c_gs_arcade", 20, z, 3, lv=6)
    for c in box(2, 0, 11, 4):
        if c not in H.way and c not in H.verge:
            H.h[c] = 8
    fixed(H, "c_gs_abbey", 7, 3, 0, lv=8)
    block_rect(H, 3, 1, 10, 4)
    stair(H, (13, 16), (13, 18))                                       # down from the south walk into the garth
    gs_all(H, GS_CLOISTER)
    bunting(H, 13, 22, 0)
    s.interact += [("trader", (11, 11)), ("recruiter", (15, 13))]
    land = {c for c in H.h if free(H, c)}
    orchard(H, name, {c for c in land if c[0] >= 22 and 2 <= c[1] <= 20}, step=3)   # the abbey orchard
    crops(H, name, {c for c in land if c[0] <= 3 and 5 <= c[1] <= 20})                                                                      # the monks' beds
    finish_town(H, name, PINES, {c for c in H.h if H.h[c] == 8 and c[0] < 12}, {c for c in H.h if H.h[c] == 5 and (c[0] >= 22 or c[0] <= 2)}, every=3)
    H.boulders = False
    H.arena = (13, 13)


GS_CLOISTER = [
    ("c_gs_house_shop", 7, 23, 3, 5), ("c_gs_cottage", 19, 25, 1, 5),                            # both face the street on the lane
    ("c_gs_well", 13, 12, 0, 6),                                                                  # the garth round its well
    ("c_gs_stall", 9, 10, 0, 6), ("c_gs_stall_cloth", 9, 14, 0, 6), ("c_gs_stall", 17, 10, 0, 6), ("c_gs_stall_cloth", 17, 14, 0, 6),
    ("c_gs_table", 11, 17, 0, 6), ("c_gs_sacks", 14, 8, 0, 6), ("c_gs_casks", 15, 16, 0, 6), ("c_gs_crates", 11, 7, 0, 6),
    ("c_gs_graves", 17, 3, 0, 8), ("c_gs_shrine", 15, 1, 0, 8), ("c_gs_lantern", 11, 6, 0, 7),
    ("c_gs_cart", 24, 12, 0, 6), ("c_gs_logs", 23, 3, 0, 6),
]


FR.SIZES["hill_campfire_1"] = (26, 26)   # owner 2027-01-01: the campfires at game scale, as the towns


@plan("hill_campfire_1", R, "campfire", "The Broken Towers")
def broken_towers(H, name, s):
    """Camp in the lee of the broken towers. Along the hill's crest two ruined towers stand apart, the tall keep to the west and a
    shattered watch tower to the east, the curtain wall between them fallen to stumps, its stones tumbled down the slopes; the
    road passes through the breach in the middle. Travellers camp on the sheltered south shelf under the wall round the fire,
    pines and old oaks on the flanks. Tiers: the south foot (5), the camp shelf (8), the crest (11), the north slope (8)."""
    def rule(x, z):
        if 6.5 <= z <= 10.5:
            return 11                                                  # the crest
        if z <= 6.5:
            return 8 if z >= 2.5 else 6
        if z <= 18.5:
            return 8
        return 5
    zones(H, name, rule, 1.1)
    path(H, [(13, 25), (13, 20), (13, 12), (13, 6), (13, 0)], [5, 8, 11, 11, 7])
    gs_all(H, [
        ("c_rh_keep", 5, 8, 0, 11), ("c_watch_ruin_6", 21, 8, 0, 11),                                  # the towers on the crest
        ("c_gs_ruinwall", 10, 9, 0, 11), ("c_gs_ruinwall", 17, 9, 0, 11),                                # the fallen curtain
        ("c_gs_blocks", 9, 12, 0, 8), ("c_gs_blocks", 18, 5, 1, 8),
        ("c_gs_spit", 8, 15, 0, 8), ("c_gs_bench", 8, 17, 0, 8),                                        # the camp under the wall
        ("c_gs_tent", 4, 14, 1, 8), ("c_gs_tent", 19, 15, 3, 8), ("c_gs_sacks", 11, 17, 0, 8),
        ("c_gs_cart", 19, 22, 0, None),
    ])
    stair(H, (10, 13), (10, 11))
    s.interact.append(("shrine", (12, 15)))                          # beside the road (explore_test: the hollow at (10, 15) was cut off)
    land = {c for c in H.h if free(H, c)}
    rubble(H, name, {c for c in land if H.h[c] in (8, 11) and 5 <= c[1] <= 12}, 5)
    grove(H, name, {c for c in land if (c[0] <= 3 or c[0] >= 22) and H.h[c] <= 8}, 3, PINES, "fl")
    grove(H, name, {c for c in land if H.h[c] <= 6}, 4, ("c_tree_broad", "c_tree_young"), "ft")
    H.pine_keep = 10 ** 6
    H.arena = (12, 16)


FR.SIZES["hill_campfire_2"] = (26, 26)


@plan("hill_campfire_2", R, "campfire", "The Ring Hill")
def ring_hill(H, name, s):
    """The shepherds' fire in the old stone ring. The hill's round top carries a ring of standing stones, older than any ruin,
    with the fire at its heart where the shepherds and travellers sit; a ditch and bank ring the top below it; a barrow mound
    with its capstone lies on the east slope; the flock grazes the lower slopes by the shepherds' tents. The road climbs from
    the south through the ring's gap and down north. Tiers: the lower slopes (5), the bank (8), the ditch (7), the ring top (10),
    the barrow (9)."""
    def rule(x, z):
        r = ((x - 12.5) ** 2 + (z - 11) ** 2) ** 0.5
        if r < 7:
            return 10
        if r < 8.2:
            return 7
        if r < 9.6:
            return 8
        if (x - 21) ** 2 + (z - 20) ** 2 < 9:
            return 9
        return 5
    zones(H, name, rule, 0.3)                                          # clean rings: the ditch and bank read as made
    path(H, [(13, 25), (13, 18), (13, 4), (13, 0)], [5, 10, 10, 6])
    for i in range(12):                                                # the ring: twelve stones round the fire, the road through a gap
        import math
        a = i * math.pi / 6 + 0.26
        x, z = round(12.5 + 5 * math.cos(a)), round(11 + 5 * math.sin(a))
        if free(H, (x, z)):
            fixed(H, "c_df_menhir", x, z, i % 4)
            H.block.append((x, z))
    gs_all(H, [
        ("c_gs_spit", 10, 11, 0, 10), ("c_gs_bench", 10, 13, 0, 10),                                  # the fire at the ring's heart
        ("c_cw_stone", 21, 20, 0, 9),                                                                  # the barrow's capstone
        ("c_gs_tent", 4, 20, 0, None), ("c_gs_tent", 7, 4, 1, None), ("c_gs_flock", 20, 5, 0, None),
        ("c_gs_flock", 5, 14, 1, None), ("c_gs_fence", 17, 23, 0, None), ("c_gs_sacks", 8, 22, 0, None),
    ])
    s.interact.append(("shrine", (12, 12)))
    land = {c for c in H.h if free(H, c)}
    grove(H, name, {c for c in land if H.h[c] == 5 and (c[0] <= 2 or c[0] >= 23 or c[1] >= 23)}, 3, ("c_tree_broad", "c_tree_young", "cliff_pine"), "sl")
    rubble(H, name, {c for c in land if H.h[c] == 8}, 7)
    H.pine_keep, H.boulders = 10 ** 6, False
    H.arena = (14, 9)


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


# ------------------------------------------------------------- the rival camps at landmark size (owner 2027-01-01: "remake the rival camps")
FR.SIZES["hill_rival_1"] = (26, 26)


@plan("hill_rival_1", R, "rival_camp", "The Taken Keep")
def taken_keep(H, name, s):
    """The rival holds the old keep on the hill's crown. The great ruined keep fills the crown's west end, a broken watch tower
    its east; the bailey below is the rival's camp, closed on the south by the stumps of the old curtain wall where the road
    comes in through the breach. Tiers: the foot (5), the outer slope (7), the bailey (9), the crown and the tower (12), the north
    brow (10)."""
    def rule(x, z):
        if z <= 2.5:
            return 10
        if z <= 9.5 and (x <= 11.5 or x >= 19.5):
            return 12
        if z <= 18.5:
            return 9
        return 7 if z <= 21.5 else 5
    zones(H, name, rule, 0.0)
    path(H, [(13, 25), (13, 22), (13, 18), (13, 10), (13, 0)], [5, 6, 9, 9, 10])
    piece(H, "c_rr_keep", 6, 6, 5, 0, rz=3)
    gs_all(H, [
        ("c_watch_ruin_6", 22, 6, 0, 12),
        ("c_gs_ruinwall", 4, 18, 0, 9), ("c_gs_ruinwall", 9, 18, 0, 9), ("c_gs_ruinwall", 18, 18, 0, 9), ("c_gs_ruinwall", 23, 18, 0, 9),
        ("c_gs_tent", 17, 12, 0, 9), ("c_gs_tent", 22, 13, 3, 9), ("c_gs_tent", 5, 14, 1, 9), ("c_gs_spit", 9, 14, 0, 9),
        ("c_gs_weaponrack", 17, 16, 0, 9), ("c_gs_brazier", 11, 16, 0, 9), ("c_gs_brazier", 15, 16, 0, 9), ("c_gs_fallenarms", 16, 7, 0, 9),
        ("c_gs_blocks", 8, 21, 0, 7), ("c_gs_cart", 20, 23, 0, 5),
    ])
    stair(H, (9, 13), (9, 10))
    stair(H, (18, 9), (20, 9))
    hung(H, [("c_hk_banner", 12, 17, 2), ("c_hk_banner", 14, 17, 2), ("c_hk_banner", 11, 6, 3)])
    land = {c for c in H.h if free(H, c)}
    rubble(H, name, {c for c in land if H.h[c] in (9, 12) and c[1] <= 11}, 5)
    grove(H, name, {c for c in land if H.h[c] in (5, 10) or c[0] <= 1 or c[0] >= 24}, 3, PINES, "tk")
    H.pine_keep = 10 ** 6
    H.boulders = False
    H.arena = (13, 13)


FR.SIZES["hill_rival_2"] = (26, 26)


@plan("hill_rival_2", R, "rival_camp", "The Siege Lines")
def siege_lines(H, name, s):
    """The rival besieges the hill town's broken wall. Along the crest the old wall stands in lengths round its gate tower; the
    siege tower has been rolled up against it in the west and the ram waits by the road; below, the rival's trench runs across the
    slope behind its mantlets, and the siege camp fills the shelf below that. The road climbs through the camp, crosses the trench
    on planks and goes in at the gate. Tiers: the foot (6), the camp shelf (8), the trench (7), the glacis (9), the crest (12)."""
    def rule(x, z):
        if z <= 7.5:
            return 12
        if z <= 11.5:
            return 9
        if z <= 13.5:
            return 7
        return 8 if z <= 20.5 else 6
    zones(H, name, rule, 0.0)
    path(H, [(13, 25), (13, 21), (13, 14), (13, 11), (13, 8), (13, 0)], [6, 8, 8, 9, 12, 12])
    for z in (12, 13):
        for x in (12, 13, 14):
            if (x, z) in H.way or (x, z) in H.verge:
                H.skin[(x, z)] = Blocks.WOOD
    fixed(H, "c_gs_gatetower", 13, 6, 0, lv=12)
    block_rect(H, 10, 5, 11, 7)
    block_rect(H, 15, 5, 16, 7)
    gs_all(H, [
        ("c_gs_ruinwall", 2, 6, 0, 12), ("c_gs_ruinwall", 7, 6, 0, 12), ("c_gs_ruinwall", 19, 6, 0, 12), ("c_gs_ruinwall", 23, 3, 0, 12),
        ("c_gs_mantlet", 4, 14, 0, 8), ("c_gs_mantlet", 9, 14, 0, 8), ("c_gs_mantlet", 18, 14, 0, 8), ("c_gs_mantlet", 22, 14, 0, 8),
        ("c_gs_tent", 5, 18, 1, 8), ("c_gs_tent", 21, 18, 3, 8), ("c_gs_spit", 9, 18, 0, 8), ("c_gs_weaponrack", 17, 20, 0, 8),
        ("c_gs_fallenarms", 21, 10, 0, 9), ("c_gs_blocks", 4, 23, 0, 6), ("c_gs_cart", 20, 23, 0, 6),
    ])
    for model, x, z, yaw, cells in (("c_siege_tower", 6, 10, 0, box(4, 9, 8, 11)), ("c_ram", 17, 10, 0, box(16, 10, 18, 10))):
        fixed(H, model, x, z, yaw, lv=9)
        H.block += cells
    hung(H, [("c_hk_banner", 12, 16, 2), ("c_hk_banner", 14, 16, 2)])
    land = {c for c in H.h if free(H, c)}
    rubble(H, name, {c for c in land if H.h[c] in (9, 12)}, 5)
    grove(H, name, {c for c in land if H.h[c] == 12 and c[1] <= 3}, 3, PINES, "sl")
    grove(H, name, {c for c in land if H.h[c] == 6}, 4, ("c_tree_broad", "c_tree_young"), "sf")
    H.pine_keep = 10 ** 6
    H.boulders = False
    H.arena = (13, 16)


if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(PLANS)):
        make(n)
