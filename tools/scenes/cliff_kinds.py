"""Cliff Terraces room kinds (owner 2026-12-31: "do all", the Fields rooms' quality). Mountain towns on stone-walled terraces and
ledges under towering rock, built as the village scenes are; the camps are landmarks of the heights. Rock rises to the mountain
scale (to ~26). Run: python tools/scenes/cliff_kinds.py [name...]"""
import sys

from kinds_common import (plan, make, zones, level, box, house, piece, wares, hung, wall_ring, stakes, finish_town, path, fixed, gs_all, bunting, FR,
                          grove, crops, tufts, free, stair, block_rect, M, Blocks, PLANS)

import straight_roads as SR  # noqa: E402

R = "cliff_terraces"
PINES = ("cliff_pine", "cliff_pine", "c_tree_young", "c_tree_broad")
HIGH = ("c_fern", "c_wf_ferns", "c_flowers_a", "c_flowers_b")


def lips(H, name, cells, every=2):
    """Dry-stone walls along the lips of the terraces in `cells`, where the ground falls away."""
    for c in sorted(cells):
        if not free(H, c) or M.hsh(name, "lip", *c) % every:
            continue
        lv = H.h[c]
        for (dx, dz), yaw in (((0, 1), 0), ((0, -1), 0), ((1, 0), 1), ((-1, 0), 1)):
            if H.h.get((c[0] + dx, c[1] + dz), lv) <= lv - 3:
                fixed(H, "c_cm_wall", *c, yaw)
                break


FR.SIZES["cliff_junction_1"] = (26, 26)   # owner 2026-12-31: towns at game scale on a village-size map, two red-roof houses


@plan("cliff_junction_1", R, "junction", "The Terrace Town")
def terrace_town(H, name, s):
    """Where the roads meet, a mountain town climbs the slope in broad walled terraces: the road zig-zags up through them, the shop
    by the lane and a cottage on the third terrace face it, the church stands on the top terrace with its tower against the rock, and the
    mountain rises sheer behind it all. Tiers: the bottom lane (4), the terraces (7, 10, 13), the church terrace (16), the rock
    (24)."""
    def rule(x, z):
        if z < 3:
            return 24 if abs(x - 13) > 2 else 16
        return 4 if z > 19.5 else 7 if z > 14.5 else 10 if z > 10 else 13 if z > 6 else 16
    zones(H, name, rule, 0.8)
    path(H, [(13, 25), (13, 22), (6, 19), (6, 15), (19, 12), (19, 8), (13, 6), (13, 0)], [4, 4, 7, 7, 10, 13, 16, 16])
    stair(H, (5, 13), (5, 10))                                         # the back steps up the west terraces
    stair(H, (2, 10), (2, 7))
    gs_all(H, [
        ("c_gs_church", 6, 5, 0, 16),
        ("c_gs_house_shop", 19, 18, 1, 7), ("c_gs_cottage", 23, 10, 1, 13),     # doors to the street
        ("c_gs_well", 10, 9, 0, 13), ("c_gs_cart", 18, 23, 0, 4), ("c_gs_casks", 9, 17, 0, 7),
        ("c_gs_washing", 2, 13, 0, 10), ("c_gs_crates", 3, 22, 0, 4),
    ])
    bunting(H, 13, 23, 0)
    H.block += [c for c in H.h if H.h[c] == 24]                       # the sheer rock: a wall, not ground
    lips(H, name, [c for c in H.h if 7 <= H.h[c] <= 16])
    finish_town(H, name, PINES, {c for c in H.h if H.h[c] >= 16 and c[1] < 3 or c[0] in (0, 25)}, {c for c in H.h if H.h[c] == 4}, every=4)
    H.boulders = False
    H.arena = (9, 22)


FR.SIZES["cliff_junction_2"] = (26, 26)


@plan("cliff_junction_2", R, "junction", "The Gate Ledge")
def gate_ledge(H, name, s):
    """The switchback gate (owner 2026-12-31 remake, from Pinterest: a road zig-zagging up a cliff face on walled terraces, a
    gate tower astride the road at the top, houses clinging to the ledge over a gorge). The lower town sits at the cliff foot
    by the south gate; the road climbs the face in three legs, each on its own walled terrace planted with pines, and passes
    under the gate tower onto the upper ledge, where the shop and a tall house stand over the gorge and the hoist swings goods
    up from the river. The mountain wall rises sheer on the west. Tiers: the gorge river (3), the lower town (4), the terraces
    (7, 10), the upper ledge (13), the rock (22)."""
    def rule(x, z):
        if x <= 2:
            return 22
        if x >= 23:
            return 3
        return 4 if z >= 20 else 7 if z >= 15 else 10 if z >= 9 else 13
    zones(H, name, rule, 0.0)
    path(H, [(13, 25), (13, 21), (6, 19), (6, 16), (19, 13), (19, 10), (13, 8), (13, 0)], [4, 4, 7, 7, 10, 10, 13, 13])
    wet = sorted(c for c in H.h if H.h[c] == 3)
    for c in wet:
        H.skin[c] = Blocks.STONE
    H.water.append((wet, "c_pc_water3"))
    H.block += [c for c in H.h if H.h[c] == 22]                       # the sheer rock: a wall, not ground
    for c in box(11, 3, 15, 7):
        if c not in H.way:
            H.h[c] = 13
    fixed(H, "c_gs_gatetower", 13, 5, 0, lv=13)
    block_rect(H, 11, 3, 11, 7)
    block_rect(H, 15, 3, 15, 7)
    gs_all(H, GS_GATE)
    for z in range(0, 26):
        if free(H, (22, z)) and z not in (5, 6, 7):
            fixed(H, "c_cm_parapet", 22, z, 3)
    fixed(H, "c_cm_hoist", 22, 6, 3)
    stair(H, (4, 7), (4, 10))                                         # down from the ledge to the west terrace
    lips(H, name, {c for c in H.h if H.h[c] in (7, 10, 13) and 3 <= c[0] <= 21}, 1)
    bunting(H, 13, 23, 0)
    s.interact += [("trader", (9, 6)), ("recruiter", (15, 22))]
    finish_town(H, name, ("cliff_pine", "cliff_pine", "c_tree_young"), {c for c in H.h if H.h[c] in (7, 10) and (c[0] <= 4 or c[0] >= 20 or M.hsh(name, "tp", *c) % 3 == 0)}, set(), every=3)
    H.boulders = False
    H.arena = (13, 12)


GS_GATE = [
    ("c_gs_house_shop", 7, 4, 3, 13), ("c_gs_house_tall", 19, 2, 1, 13),                         # the upper ledge
    ("c_gs_sacks", 20, 7, 0, 13), ("c_gs_crates", 9, 8, 0, 13),
    ("c_gs_cottage", 5, 23, 3, 4), ("c_gs_stall", 17, 22, 0, 4), ("c_gs_stall_cloth", 21, 24, 0, 4),   # the lower town
    ("c_gs_well", 17, 25, 0, 4), ("c_gs_washing", 9, 21, 0, 4), ("c_gs_cart", 9, 18, 0, 7),
    ("c_gs_brazier", 16, 11, 0, 10), ("c_gs_logs", 9, 11, 0, 10),
]


FR.SIZES["cliff_shop_1"] = (26, 26)


@plan("cliff_shop_1", R, "shop", "The Quarry Market")
def quarry_market(H, name, s):
    """Market day on the quarry floor: the worked-out quarry is a bowl of stepped benches cut into the mountain, the stalls stand on
    the flat floor among the cut blocks, the crane still swings on the first bench, the shop and the quarrymen's smithy face the
    floor from the first bench; the road comes in at the open mouth and climbs out over the benches. Tiers: the floor (5), the
    benches (9, 13), the rock (24)."""
    def rule(x, z):
        r = ((x - 13) ** 2 + ((z - 15) * 1.2) ** 2) ** 0.5
        if z > 19.5:
            return 5
        return 5 if r < 7 else 9 if r < 10 else 13 if r < 13 else 24
    zones(H, name, rule, 0.5)
    path(H, [(13, 25), (13, 16), (7, 12), (7, 7), (13, 4), (13, 0)], [5, 5, 9, 11, 13, 16])
    stair(H, (5, 12), (1, 12))                                         # cut steps up to the top bench, west and east
    stair(H, (20, 12), (24, 12))
    for c in H.h:
        if H.h[c] == 5:
            H.skin[c] = Blocks.STONE
    H.block += [c for c in H.h if H.h[c] == 24]                       # the sheer rock: a wall, not ground
    fixed(H, "c_rh_crane", 19, 9, 2, lv=9)
    block_rect(H, 18, 8, 20, 10)
    gs_all(H, [
        ("c_gs_house_shop", 21, 15, 1, 9), ("c_gs_house_burnt", 4, 17, 3, 9),   # the shop faces the floor; the smithy burnt out in the war
        ("c_gs_stall", 10, 18, 0, 5), ("c_gs_stall_cloth", 16, 18, 0, 5), ("c_gs_stall", 16, 12, 0, 5),
        ("c_gs_blocks", 10, 22, 0, 5), ("c_gs_blocks", 17, 22, 0, 5), ("c_gs_well", 16, 15, 0, 5),
        ("c_gs_anvil", 7, 21, 0, 5), ("c_gs_crates", 11, 11, 0, None), ("c_gs_cart", 20, 23, 0, 5),
    ])
    bunting(H, 13, 20, 0)
    s.interact += [("trader", (11, 16)), ("recruiter", (15, 20))]
    lips(H, name, [c for c in H.h if 9 <= H.h[c] <= 13], 3)
    finish_town(H, name, PINES, {c for c in H.h if H.h[c] == 13 and (c[0] < 3 or c[0] > 22)}, set(), every=4)
    H.boulders = False
    H.arena = (13, 18)


FR.SIZES["cliff_shop_2"] = (26, 26)


@plan("cliff_shop_2", R, "shop", "The Shepherds' Refuge")
def shepherds_fair(H, name, s):
    """Shearing day at the tarn (owner 2026-12-31 remake, from Pinterest: a mountain bowl round a dark tarn, dry-stone sheep
    folds spread over the pasture, a stone watch house on its knoll, a summer market of shepherds). Peaks wall the bowl in on
    three sides; the tarn lies in its upper half under the north col, the watch house on the knoll over it. The road comes up
    from the south between the folds, full of flocks brought down for the shearing, past the stalls, skirts the tarn's west
    shore and climbs to the col. Tiers: the tarn (7), the pasture (8), the shore (9), the knoll and the col (10), the peaks (24)."""
    RIM = (19, 17, 21, 18, 20)                                          # owner 2027-01-01: a stepped mountain wall, not one slab
    def rule(x, z):
        x, z = int(x), int(z)
        if x <= 1 or x >= 24 or (z <= 1 and abs(x - 13) > 2):
            outer = x in (0, 25) or z == 0
            return RIM[((z if x in (0, 1, 24, 25) else x) // 6 + (x >= 24) * 2) % 5] if outer else 13
        if (x <= 4 and z <= 3) or (x <= 2 and z >= 23) or (x >= 22 and z <= 2):
            return 12                                                  # rock shoulders stepping down into the bowl
        if x >= 19 and z <= 6:
            return 10
        return 9 if z <= 12 else 8
    zones(H, name, rule, 0.0)
    path(H, [(13, 25), (13, 15), (6, 12), (6, 4), (13, 2), (13, 0)], [8, 8, 9, 9, 10, 10])
    H.block += [c for c in H.h if H.h[c] >= 17]                       # the peaks: a wall, not ground
    tarn = [c for c in H.h if ((c[0] - 13) / 5.2) ** 2 + ((c[1] - 7) / 3.6) ** 2 <= 1 and c not in H.way and c not in H.verge]
    for c in tarn:
        H.h[c], H.skin[c] = 7, Blocks.STONE
    H.water.append((tarn, "c_pc_water7"))
    piece(H, "c_sw_watchhouse", 21, 3, 1)
    stair(H, (18, 7), (21, 7))
    folds = []
    for x0, z0, x1, z1 in ((3, 14, 9, 19), (3, 19, 9, 24), (18, 14, 23, 19), (19, 19, 23, 24)):
        folds += [(x, z) for x in range(x0, x1 + 1) for z in (z0, z1)] + [(x, z) for x in (x0, x1) for z in range(z0 + 1, z1)]
    gates = {(9, 16), (9, 21), (18, 16), (19, 21)}
    for c in sorted(set(folds)):
        if free(H, c) and c not in gates:
            fixed(H, "c_cm_wall", *c, 0 if c[1] in (14, 19, 24) else 1)
            H.block.append(c)
    for x, z in ((6, 16), (6, 21), (21, 16), (21, 21)):                 # a flock in every fold
        H.fixed.append(("c_gs_flock", x, z, H.h[(x, z)], (x + z) % 4))
        block_rect(H, x - 1, z - 1, x, z)
    gs_all(H, GS_SHEEP)
    bunting(H, 13, 13, 0)
    s.interact += [("trader", (12, 18)), ("recruiter", (14, 16))]   # beside the street (explore_test: the shelf at (14, 9) was cut off)
    grove(H, name, {c for c in H.h if H.h[c] in (12, 13) and free(H, c)}, 1, PINES, "sh")   # pines on the ledge and shoulders
    finish_town(H, name, PINES, {c for c in H.h if H.h[c] < 12 and (c[0] in (2, 23) or c[1] == 2)}, set(), every=3)
    H.boulders = False
    H.arena = (13, 19)


GS_SHEEP = [
    ("c_gs_house_shop", 21, 11, 1, 9), ("c_gs_cottage", 16, 23, 1, 8),                              # doors to the road
    ("c_gs_stall", 11, 18, 3, 8), ("c_gs_stall_cloth", 15, 17, 1, 8), ("c_gs_sacks", 11, 21, 0, 8),
    ("c_gs_brazier", 9, 12, 0, 9), ("c_gs_logs", 16, 12, 0, 9), ("c_gs_cart", 10, 11, 0, 8),
]


FR.SIZES["cliff_campfire_1"] = (26, 26)   # owner 2027-01-01: the campfires at game scale, as the towns


@plan("cliff_campfire_1", R, "campfire", "The Hermit Spire")
def hermit_spire(H, name, s):
    """Pilgrims' camp under the hermit's spire. A needle of rock stands clear of the mountain wall with the hermit's tower on its
    top, high over everything; at its foot a ledge with the pilgrims' shrine, and below that the camp terrace round the fire,
    tents in the lee of the rock; pines crowd the shoulders either side and scree falls away to the south. The road climbs
    from the scree past the camp and the spire's foot and out north through a cleft in the wall. Tiers: the scree (7), the camp
    terrace (10), the spire's foot (12), the shoulders (16-18), the mountain wall (22), the spire (30)."""
    def rule(x, z):
        if (x - 8) ** 2 + (z - 10) ** 2 < 7:
            return 30                                                  # the needle, the highest thing in the room
        if z <= 4.5:
            return 22
        if x <= 3.5 and z <= 15:
            return 16
        if x >= 20.5 and z <= 13:
            return 18
        if z >= 21.5:
            return 7
        return 12 if z <= 13.5 else 10
    zones(H, name, rule, 0.8)
    path(H, [(13, 25), (13, 21), (15, 17), (15, 10), (13, 6), (13, 0)], [7, 9, 11, 13, 15, 18])
    SR.block_rect(H, 6, 8, 10, 12)
    fixed(H, "c_hermit_tower", 8, 10, 0, lv=30)
    gs_all(H, [
        ("c_gs_shrine", 11, 12, 0, 12), ("c_gs_lantern", 5, 13, 0, 12),                               # the spire's foot
        ("c_gs_spit", 8, 17, 0, 10), ("c_gs_bench", 8, 19, 0, 10),                                    # the pilgrims' fire
        ("c_gs_tent", 4, 18, 1, 10), ("c_gs_tent", 19, 17, 3, 10), ("c_gs_sacks", 11, 20, 0, 10),
        ("c_gs_cart", 19, 22, 0, None),
    ])
    stair(H, (10, 15), (10, 13))
    s.interact.append(("shrine", (10, 17)))
    land = {c for c in H.h if free(H, c)}
    grove(H, name, {c for c in land if H.h[c] in (16, 18) or (H.h[c] == 22 and c[1] >= 2)}, 3, PINES, "tp")
    grove(H, name, {c for c in land if H.h[c] == 7}, 5, ("c_scree_a", "c_scree_b", "c_boulder_a"), "sc")
    H.arena = (12, 18)


FR.SIZES["cliff_campfire_2"] = (26, 26)


@plan("cliff_campfire_2", R, "campfire", "The Old Mine")
def old_mine(H, name, s):
    """Camp in the old mine's yard. The mountain wall rises at the back with the timbered adits driven into its foot; the pit's
    headframe stands over the shaft on the spoil bench to the east, its winch and the ore carts beside it; the miners' long
    bunkhouse sits against the west spoil heap; travellers camp round the fire in the yard between, the lamps lit. The road comes
    up the scree from the south, crosses the yard and climbs out north through a cutting. Tiers: the scree (8), the yard (10),
    the shaft bench (12), the west spoil heap (14), the mountain (24)."""
    def rule(x, z):
        if z <= 6.5:
            return 24
        if x >= 16.5 and z <= 16:
            return 12
        if x <= 3.5:
            return 14
        if z >= 21.5:
            return 8
        return 10
    zones(H, name, rule, 0.8)
    path(H, [(13, 25), (13, 21), (13, 10), (13, 6), (13, 0)], [8, 10, 10, 13, 18])
    gs_all(H, [
        ("c_fq_headframe", 20, 11, 0, 12), ("c_gs_winch", 20, 15, 0, 12), ("c_gs_ore", 17, 8, 0, 12),   # the shaft
        ("c_gs_house_low", 7, 17, 0, 10),                                                                # the bunkhouse
        ("c_gs_spit", 9, 12, 0, 10), ("c_gs_bench", 9, 14, 0, 10), ("c_gs_tent", 20, 21, 3, None),        # the camp
        ("c_gs_minelamp", 11, 9, 0, 10), ("c_gs_minelamp", 15, 18, 0, 10), ("c_gs_ore", 5, 9, 1, 10),
        ("c_gs_cart", 9, 22, 0, None),
    ])
    for x in (6, 9, 17):                                               # the adits in the mountain's foot
        fixed(H, "c_mn_beam", x, 7, 0, lv=H.h[(x, 7)])
    stair(H, (15, 13), (17, 13))
    s.interact.append(("shrine", (11, 13)))
    land = {c for c in H.h if free(H, c)}
    grove(H, name, {c for c in land if H.h[c] == 14}, 3, ("c_scree_a", "c_scree_b", "c_boulder_a", "c_scree_a"), "sp")
    grove(H, name, {c for c in land if H.h[c] == 24 and c[1] >= 2}, 3, PINES, "tp")
    grove(H, name, {c for c in land if H.h[c] == 8}, 4, ("c_scree_a", "c_boulder_b", "cliff_pine"), "sc")
    H.arena = (12, 16)


@plan("cliff_rival_1", R, "rival_camp", "The Eyrie Tower")
def eyrie_tower(H, name, s):
    """The rival holds the eyrie: a timber tower on the crag's highest shelf, the camp spread over the shelves below it in steps,
    stakes along every lip, tents and banners and racks; the road climbs the shelves beneath. Tiers: the lower shelf (6), the camp
    shelf (10), the tower shelf (14), the peaks (24)."""
    def rule(x, z):
        if x > 16.5 and z < 8:
            return 14 if x < 20.5 else 24
        if x < 2.5:
            return 24
        return 6 if z > 13.5 else 10
    zones(H, name, rule, 0.8)
    path(H, [(11, 20), (11, 14), (11, 9), (11, 0)], [6, 10, 10, 13])
    piece(H, "c_op_tower", 18, 4, 1)
    stair(H, (15, 7), (17, 7), (17, 8))
    shelf = {c for c in H.h if H.h[c] in (10, 14)}
    stakes(H, [c for c in shelf if any(H.h.get((c[0] + dx, c[1] + dz), 99) < H.h[c] - 2 for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
               and c not in H.verge], shelf)
    hung(H, [("c_hk_banner", 10, 12, 2), ("c_hk_banner", 12, 12, 2), ("c_hk_banner", 17, 6, 0)])
    wares(H, [("c_gq_tent", 5, 6, 1), ("c_t_hidetent", 6, 11, 1), ("c_gq_tent", 15, 11, 3), ("c_wt_ashes", 8, 9, 0), ("c_f_rack", 14, 9, 0),
              ("c_cart", 16, 16, 1), ("c_f_crates", 5, 16, 0), ("c_brazier", 13, 7, 0), ("c_woodstack", 7, 4, 0)])
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] == 24}, 4, PINES, "tp")
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", HIGH)
    H.arena = (10, 10)


@plan("cliff_rival_2", R, "rival_camp", "The Gorge Bridge")
def gorge_bridge(H, name, s):
    """The rival holds the high bridge over the gorge: the gorge cuts across the room to the river far below, the road crosses it on
    the bridge's single stone arch, and the rival's camp fills both heads, staked and bannered, a barricade of carts on the north
    head. Tiers: the river (3), the gorge walls, the south head (14), the north head (14), the peaks (24)."""
    def rule(x, z):
        if 8.5 <= z <= 12.5:
            return 3
        if x < 1.5 or x > 20.5:
            return 24
        return 14
    zones(H, name, rule, 0.5)
    path(H, [(11, 20), (11, 0)], [14, 14])
    wet = sorted(c for c in H.h if H.h[c] == 3)
    for c in wet:
        H.skin[c] = Blocks.STONE
    H.water.append((wet, "c_pc_water3"))
    for z in range(8, 13):
        for x in (10, 11, 12):
            H.skin[(x, z)] = Blocks.STONE
    for z in range(8, 13):                                             # the bridge's arches on both faces of its pier
        for lv in (3, 9):
            H.fixed += [("c_rh_vaultface", 9, z, lv, 1), ("c_rh_vaultface", 13, z, lv, 3)]
    for z in range(7, 14):
        H.fixed += [("c_cm_parapet", 10, z, 14, 1), ("c_cm_parapet", 12, z, 14, 3)]
    heads = {c for c in H.h if H.h[c] == 14}
    stakes(H, [c for c in heads if c[1] in (7, 13) and c not in H.verge], heads)
    hung(H, [("c_hk_banner", 10, 7, 2), ("c_hk_banner", 12, 7, 2), ("c_hk_banner", 10, 13, 0), ("c_hk_banner", 12, 13, 0)])
    wares(H, [("c_cart", 9, 5, 1), ("c_cart", 13, 5, 1), ("c_gq_tent", 5, 4, 1), ("c_t_hidetent", 17, 4, 3), ("c_gq_tent", 6, 16, 1),
              ("c_t_hidetent", 16, 17, 3), ("c_wt_ashes", 8, 17, 0), ("c_f_rack", 14, 15, 0), ("c_brazier", 9, 15, 0), ("c_f_crates", 14, 3, 0),
              ("c_woodstack", 4, 18, 0)])
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] == 24}, 3, PINES, "tp")
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", HIGH)
    H.arena = (11, 16)


# ------------------------------------------------------------- the rival camps at landmark size (owner 2027-01-01: "remake the rival camps")
from kinds_common import palisade as gs_palisade   # noqa: E402

FR.SIZES["cliff_rival_1"] = (26, 26)


@plan("cliff_rival_1", R, "rival_camp", "The Barred Pass")
def barred_pass(H, name, s):
    """The rival has barred the pass. Two cliff walls close in from east and west with ledges on their faces; across the gap
    between them stands the stone gate fort, its gate the only way through, stakes closing the last yards to the rock on either
    side. Behind it, on the higher floor of the pass, the rival's tents and fire, and a ramp up to the west ledge where their
    lookouts stand; in front, the lower pass is a killing ground of chevaux-de-frise. Tiers: the south foot (7), the outer pass
    (9), the inner pass (11), the ledges (15, 16), the cliff tops (22, 24)."""
    def rule(x, z):
        if x <= 3.5:
            return 24
        if x <= 6.5:
            return 16
        if x >= 21.5:
            return 22
        if x >= 19.5:
            return 15
        if z <= 9.5:
            return 11
        return 7 if z >= 20.5 else 9
    zones(H, name, rule, 0.0)
    path(H, [(13, 25), (13, 21), (13, 11), (13, 9), (13, 0)], [7, 9, 9, 11, 13])
    fixed(H, "c_gatefort", 13, 10, 0, lv=H.h[(13, 10)])
    SR.block_rect(H, 10, 9, 11, 11)
    SR.block_rect(H, 15, 9, 16, 11)
    gs_palisade(H, [(x, 10) for x in range(7, 10)], 0)
    gs_palisade(H, [(x, 10) for x in range(17, 20)], 0)
    stair(H, (11, 4), (6, 4))
    gs_all(H, [
        ("c_gs_tent", 9, 7, 1, 11), ("c_gs_tent", 18, 6, 3, 11), ("c_gs_spit", 16, 2, 0, 11), ("c_gs_weaponrack", 9, 1, 0, 11),
        ("c_gs_brazier", 11, 13, 0, 9), ("c_gs_brazier", 15, 13, 0, 9),
        ("c_gs_chevfrise", 9, 16, 0, 9), ("c_gs_chevfrise", 17, 16, 0, 9), ("c_gs_fallenarms", 17, 19, 0, 9),
        ("c_gs_crates", 5, 2, 0, 16), ("c_gs_cart", 9, 23, 0, 7),
    ])
    hung(H, [("c_hk_banner", 12, 12, 2), ("c_hk_banner", 14, 12, 2), ("c_hk_banner", 6, 6, 1)])
    land = {c for c in H.h if free(H, c)}
    grove(H, name, {c for c in land if H.h[c] >= 15}, 4, PINES, "cl")
    H.pine_keep = 10 ** 6
    H.arena = (13, 15)


FR.SIZES["cliff_rival_2"] = (26, 26)


@plan("cliff_rival_2", R, "rival_camp", "The Cliff Barracks")
def cliff_barracks(H, name, s):
    """The rival's barracks under the cliff. The barracks, a tall house and its low mess hall, stand on their own terrace against the foot of the north wall, its
    yard beside it where the road climbs through; below, the drill shelf with its racks and the practice ground, and the road
    comes up from the south foot. The road leaves north through a notch cut in the wall; an eastern crag stands over it all.
    Tiers: the south foot (6), the drill shelf (8), the yard (11), the hall terrace (13), the crag (18), the wall (24)."""
    def rule(x, z):
        if z <= 3.5:
            return 24
        if x >= 21.5 and z <= 14.5:
            return 18
        if x <= 11.5 and z <= 12.5:
            return 13
        if z <= 14.5:
            return 11
        return 8 if z <= 20.5 else 6
    zones(H, name, rule, 0.0)
    path(H, [(13, 25), (13, 21), (13, 15), (13, 11), (13, 4), (13, 0)], [6, 6, 8, 11, 11, 15])
    stair(H, (8, 17), (8, 12))
    gs_all(H, [
        ("c_gs_house_back", 3, 8, 1, 13), ("c_gs_house_low", 9, 8, 0, 13),                               # the barracks and the mess
        ("c_gs_tent", 16, 6, 3, 11), ("c_gs_tent", 20, 10, 3, None), ("c_gs_spit", 16, 10, 0, 11), ("c_gs_weaponrack", 4, 14, 0, 11),
        ("c_gs_weaponrack", 17, 17, 0, 8), ("c_gs_weaponrack", 17, 19, 0, 8), ("c_gs_fallenarms", 4, 18, 0, 8),
        ("c_gs_mantlet", 21, 18, 1, 8), ("c_gs_brazier", 11, 17, 0, 8), ("c_gs_cart", 20, 23, 0, 6), ("c_gs_crates", 5, 23, 0, 6),
    ])
    hung(H, [("c_hk_banner", 11, 9, 1), ("c_hk_banner", 15, 14, 2)])
    land = {c for c in H.h if free(H, c)}
    grove(H, name, {c for c in land if H.h[c] >= 18 or (H.h[c] == 6 and (c[0] <= 8 or c[0] >= 18))}, 4, PINES, "cb")
    H.pine_keep = 10 ** 6
    H.arena = (14, 17)


if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(PLANS)):
        make(n)
