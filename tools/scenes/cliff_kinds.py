"""Cliff Terraces room kinds (owner 2026-12-31: "do all", the Fields rooms' quality). Mountain towns on stone-walled terraces and
ledges under towering rock, built as the village scenes are; the camps are landmarks of the heights. Rock rises to the mountain
scale (to ~26). Run: python tools/scenes/cliff_kinds.py [name...]"""
import sys

from kinds_common import (plan, make, zones, level, box, house, piece, wares, hung, wall_ring, stakes, finish_town, path, fixed, gs_all, bunting, FR,
                          grove, crops, tufts, free, stair, block_rect, M, Blocks, PLANS)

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
        ("c_gs_washing", 2, 13, 0, 10), ("c_gs_crates", 3, 22, 0, 4), ("c_gs_hives", 23, 22, 0, 4),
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
    """The roads meet on a ledge town: the mountain wall rises sheer on the west, the ground drops away east to the river far below;
    the shop stands with its back to the rock and a cottage over the drop, both facing the street, a parapet runs along the drop,
    the hoist swings goods up from the river, and the road leaves north through the town's gate. Tiers: the river (3), the east
    shelf (11), the ledge (12), the rock shelf (13), the rock (26)."""
    def rule(x, z):
        if x < 6.5:
            return 26 if x < 4 else 13
        if x > 19.5:
            return 3 if x > 21.5 else 11
        return 12
    zones(H, name, rule, 0.6)
    path(H, [(13, 25), (13, 0)], [12, 12])
    wet = sorted(c for c in H.h if H.h[c] == 3)
    for c in wet:
        H.skin[c] = Blocks.STONE
    H.water.append((wet, "c_pc_water3"))
    H.block += [c for c in H.h if H.h[c] == 26]                       # the sheer rock: a wall, not ground
    fixed(H, "c_cm_gate", 13, 2, 0)
    gs_all(H, [
        ("c_gs_house_shop", 9, 10, 3, 12), ("c_gs_cottage", 16, 18, 1, 12),     # doors to the street
        ("c_gs_cart", 16, 9, 0, 12), ("c_gs_crates", 17, 13, 0, 12), ("c_gs_well", 16, 4, 0, 12), ("c_gs_brazier", 10, 15, 0, 12),
        ("c_gs_washing", 9, 21, 0, 12), ("c_gs_sacks", 9, 4, 0, 12),
    ])
    for z in range(0, 26):
        if free(H, (19, z)) and not 12 <= z <= 14:
            fixed(H, "c_cm_parapet", 19, z, 3)
    fixed(H, "c_cm_hoist", 19, 13, 3)
    bunting(H, 13, 7, 0)
    bunting(H, 13, 16, 0)
    finish_town(H, name, PINES, {c for c in H.h if H.h[c] in (11, 13)}, set(), every=4)
    H.boulders = False
    H.arena = (13, 12)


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
        ("c_gs_house_shop", 21, 15, 1, 9), ("c_gs_house_smith", 4, 17, 3, 9),   # doors to the floor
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


@plan("cliff_shop_2", R, "shop", "The Shepherds' Fair")
def shepherds_fair(H, name, s):
    """The shepherds' fair on the high pasture: the dry-stone folds stand empty for the sale, the stalls between them, the domed stone
    huts round the green, the shop and a cottage facing the road, the watch house on its knoll over it all; the peaks wall the
    pasture in. Tiers: the pasture (8), the upper green (9), the knoll and the north col (10), the peaks (24)."""
    def rule(x, z):
        if x < 2.5 or x > 22.5 or z < 2:
            return 10 if abs(x - 13) < 2 and z < 2 else 24
        if x > 16.5 and z < 9:
            return 10
        return 9 if z < 10 else 8
    zones(H, name, rule, 0.5)
    path(H, [(13, 25), (13, 11), (13, 0)], [8, 9, 10])
    H.block += [c for c in H.h if H.h[c] == 24]                       # the peaks: a wall, not ground
    piece(H, "c_sw_watchhouse", 20, 5, 1)
    folds = [(x, z) for x in range(4, 10) for z in (13, 18)] + [(x, z) for x in (4, 9) for z in range(14, 18)]
    folds += [(x, z) for x in range(16, 22) for z in (12, 16)] + [(x, z) for x in (16, 21) for z in range(13, 16)]
    for c in folds:
        if free(H, c) and c not in ((6, 18), (9, 15), (16, 14), (18, 16)):         # the fold gates
            fixed(H, "c_cm_wall", *c, 0 if c[1] in (13, 18, 12, 16) and c[0] not in (4, 9, 16, 21) else 1)
            H.block.append(c)
    for x, z, yaw in ((9, 4, 0), (4, 22, 1)):
        piece(H, "c_ct_hut", x, z, 1, yaw)
    gs_all(H, [
        ("c_gs_house_shop", 5, 7, 3, 9), ("c_gs_cottage", 19, 21, 1, 8),       # doors to the road
        ("c_gs_stall", 10, 10, 0, 9), ("c_gs_stall_cloth", 16, 10, 0, 9), ("c_gs_stall", 10, 21, 0, 8),
        ("c_gs_sacks", 6, 15, 0, 8), ("c_gs_logs", 10, 7, 0, 9),
    ])
    bunting(H, 13, 16, 0)
    s.interact += [("trader", (12, 14)), ("recruiter", (14, 8))]
    finish_town(H, name, PINES, {c for c in H.h if H.h[c] < 24 and (c[0] in (3, 22) or c[1] == 2)}, set(), every=4)
    H.boulders = False
    H.arena = (13, 15)


@plan("cliff_campfire_1", R, "campfire", "The Hermit Spire")
def hermit_spire(H, name, s):
    """Travellers camp at the foot of the hermit's spire: a needle of rock stands out from the cliff with the hermits' chapel on its
    top, a flight of timber stairs winding up its side; the fire is in the lee at its foot among the boulders, the cliff behind,
    the scree slopes falling away in front. Tiers: the scree (5), the foot (8), the spire (20), the cliff (26)."""
    def rule(x, z):
        if ((x - 7) ** 2 + (z - 8) ** 2) < 7:
            return 20                                                  # the spire
        if z < 3.5:
            return 26
        return 8 if z < 13 else 5
    zones(H, name, rule, 0.5)
    path(H, [(11, 20), (11, 14), (11, 6), (11, 0)], [5, 8, 8, 12])
    fixed(H, "c_cm_chapel", 7, 8, 0)
    wares(H, [("c_wt_ashes", 12, 10, 0), ("c_t_hidetent", 15, 9, 3), ("c_gq_tent", 15, 13, 0), ("c_woodstack", 9, 12, 0), ("c_f_sacks", 13, 8, 0),
              ("c_cart", 17, 11, 1), ("c_boulder_a", 4, 13, 0), ("c_boulder_b", 18, 7, 1)])
    s.interact.append(("shrine", (12, 12)))
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] == 5}, 4, ("c_scree_a", "c_scree_b", "c_boulder_a", "cliff_pine"), "sc")
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] == 26}, 4, PINES, "tp")
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", HIGH)
    H.arena = (12, 12)


@plan("cliff_campfire_2", R, "campfire", "The Old Mine")
def old_mine(H, name, s):
    """Travellers camp in the yard of the old mine: the mine's timber head-frames stand against the cliff where the shafts went in,
    the spoil heaps and ore piles about, the lamp posts and the miners' sheds; the fire burns by the cart track; the mountain rises
    behind. Tiers: the yard (6), the spoil benches (9), the cliff (24)."""
    def rule(x, z):
        if z < 5.5:
            return 24
        return 9 if (x < 5 or x > 17) else 6
    zones(H, name, rule, 0.8)
    path(H, [(11, 20), (11, 7), (11, 0)], [6, 6, 12])
    for x in (6, 9, 14, 17):
        fixed(H, "c_mn_beam", x, 6, 0, lv=H.h[(x, 6)])
    for x, z in ((4, 10), (18, 9), (5, 16), (17, 16)):
        fixed(H, "c_mn_ore", x, z, (x + z) % 4)
    for x, z in ((8, 9), (14, 9), (8, 15)):
        fixed(H, "c_mn_lamp", x, z, 0)
    piece(H, "c_mw_hut", 19, 13, 1, 3)
    wares(H, [("c_wt_ashes", 9, 12, 0), ("c_t_hidetent", 7, 13, 1), ("c_gq_tent", 14, 13, 3), ("c_cart", 13, 10, 1), ("c_woodstack", 15, 16, 0),
              ("c_f_crates", 9, 17, 0), ("c_q_blocks", 4, 13, 0)])
    s.interact.append(("shrine", (10, 13)))
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] == 9}, 4, ("c_scree_a", "c_scree_b", "c_boulder_a"), "sp")
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] == 24}, 4, PINES, "tp")
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", HIGH)
    H.arena = (10, 15)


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


if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(PLANS)):
        make(n)
