"""Deep Forest room kinds (owner 2026-12-31: "do all", the Fields rooms' quality). Forest villages under giant trees, stockades and
clearings, built as the village scenes are; the camps are landmarks of the deep wood. Run: python tools/scenes/forest_kinds.py [name...]"""
import sys

from kinds_common import (plan, make, zones, level, box, house, piece, wares, hung, wall_ring, stakes, finish_town, path, fixed,
                          grove, crops, tufts, free, stair, block_rect, M, Blocks, PLANS)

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
    rim = {c for c in cells if c[0] <= 2 or c[0] >= 20 or c[1] <= 2 or c[1] >= 18}
    grove(H, name, {c for c in rim if free(H, c)}, 4, WOOD, "wd")
    grove(H, name, {c for c in cells - rim if free(H, c)}, 9, WOOD, "wi")


@plan("forest_junction_1", R, "junction", "The Oak Green", "dusk")
def oak_green(H, name, s):
    """The roads meet on the green of a forest village, and on the green stands the great oak the village is named for, its crown
    over half the room; the road bends round its roots. The foresters' houses ring the green on their banks, the woodpiles and the
    saw horse by the lane; the deep wood presses in behind. Tiers: the lane (5), the green (6), the house banks (8), the wood (11)."""
    def rule(x, z):
        r = ((x - 11) ** 2 + (z - 10) ** 2) ** 0.5
        return 6 if r < 6.5 else 8 if r < 9.5 else 11
    zones(H, name, rule, 1.3)
    path(H, [(11, 20), (11, 16), (7, 14), (7, 7), (11, 5), (11, 0)], [5, 6, 6, 6, 6, 9])
    fixed(H, "c_fo_crown_oak", 13, 10, 0)
    block_rect(H, 12, 9, 14, 11)
    level(H, box(11, 8, 15, 12), 6)
    for model, x, z, yaw in (("c_house_low", 3, 9, 1), ("c_house_cot", 4, 4, 1), ("c_mw_hut", 18, 5, 3), ("c_house_cot", 19, 11, 3),
                             ("c_house_low", 17, 17, 2), ("c_house_cot", 4, 17, 2)):
        house(H, model, x, z, yaw)
    wares(H, [("c_woodstack", 9, 12, 0), ("c_vb_logs", 15, 15, 1), ("c_wt_axestump", 9, 9, 0), ("c_cart", 14, 6, 1), ("c_well", 9, 15, 0),
              ("c_brazier", 16, 9, 0), ("c_f_casks", 10, 7, 0), ("c_washing", 2, 12, 0), ("c_hives", 20, 15, 0)])
    hung(H, [("c_vb_bunting", 10, 11, 1)])
    woods(H, name, {c for c in H.h if H.h[c] >= 11}, 2)
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", FLOOR)
    H.arena = (9, 11)


@plan("forest_junction_2", R, "junction", "The Stockade Gate", "dusk")
def stockade_gate(H, name, s):
    """The foresters' stockade where the roads meet: the timber wall rings the village with a gate tower over the road at each end;
    inside, the headman's hall on its mound, the houses and smoke-sheds round the yard; outside, the wood comes to the ditch.
    Tiers: the ditch (4), the outside (6), the yard (7), the hall mound (10)."""
    def rule(x, z):
        if 2.5 <= x <= 19.5 and 2.5 <= z <= 17.5:
            return 10 if (x < 8 and z < 8) else 7
        return 4 if (1.5 <= x <= 20.5 and 1.5 <= z <= 18.5) else 6
    zones(H, name, rule, 0.4)
    path(H, [(11, 20), (11, 18), (11, 2), (11, 0)], [6, 7, 7, 6])
    yard = {c for c in H.h if H.h[c] in (7, 10)}
    ring = {c for c in yard if any((c[0] + dx, c[1] + dz) not in yard for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    palisade(H, name, ring - set(H.way) - set(H.verge), yard)
    for z, yaw in ((17, 0), (3, 0)):
        fixed(H, "c_hf_gatetower", 11, z, yaw)
    piece(H, "c_hf_hall", 5, 5, 1)
    for model, x, z, yaw in (("c_house_low", 16, 5, 3), ("c_house_cot", 16, 10, 3), ("c_mw_hut", 5, 14, 1), ("c_house_cot", 16, 15, 3)):
        house(H, model, x, z, yaw)
    stair(H, (8, 9), (6, 9))
    hung(H, [("c_hk_banner", 10, 16, 2), ("c_hk_banner", 12, 16, 2)])
    wares(H, [("c_woodstack", 9, 13, 0), ("c_cart", 13, 12, 1), ("c_f_rack", 8, 11, 1), ("c_well", 13, 7, 0), ("c_brazier", 9, 7, 0),
              ("c_f_crates", 13, 15, 0), ("c_vb_logs", 4, 11, 0)])
    woods(H, name, {c for c in H.h if H.h[c] == 6}, 2)
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", FLOOR)
    H.arena = (10, 10)


@plan("forest_shop_1", R, "shop", "The Woodcutters' Market", "dusk")
def woodcutters_market(H, name, s):
    """Market day in the felling: a clearing cut out of the deep wood, its stumps still standing, where the woodcutters sell what the
    forest gives; stalls between the log stacks and the saw pit, the woodcutters' houses on the bank, the timber stacked for the
    carts by the road; the giants left standing at the clearing's edge. Tiers: the clearing (5), the stack yard (6), the bank (9),
    the wood (12)."""
    def rule(x, z):
        if 4 <= x <= 18 and 4 <= z <= 17:
            return 5 if x < 13 else 6
        return 9 if z > 17 or x < 4 else 12
    zones(H, name, rule, 1.5)
    path(H, [(11, 20), (11, 17), (14, 15), (14, 7), (11, 5), (11, 0)], [7, 6, 6, 6, 6, 10])
    giant(H, 3, 3)
    giant(H, 19, 16)
    for model, x, z, yaw in (("c_house_low", 2, 10, 1), ("c_house_cot", 3, 16, 1), ("c_mw_hut", 19, 4, 3), ("c_house_shop", 19, 10, 3)):
        house(H, model, x, z, yaw)
    hung(H, [("c_vb_bunting", 9, 10, 0)])
    wares(H, [("c_stall_bread", 7, 7, 0), ("c_stall_cloth", 10, 7, 0), ("c_stall_bread", 7, 13, 2), ("c_stall_cloth", 10, 14, 2),
              ("c_vb_logs", 16, 9, 1), ("c_vb_logs", 16, 12, 1), ("c_log", 6, 10, 1), ("c_woodstack", 12, 11, 0), ("c_cart", 15, 17, 1),
              ("c_f_rack", 5, 15, 1), ("c_f_anvil", 17, 6, 0), ("c_well", 9, 11, 0), ("c_f_crates", 12, 8, 0), ("c_f_sacks", 6, 5, 0)])
    for c in sorted(box(5, 5, 12, 16)):
        if free(H, c) and M.hsh(name, "st", *c) % 9 == 0:
            H.props.append(("c_wt_axestump", c[0], c[1], M.hsh(name, "sy", *c) % 4))
    s.interact += [("trader", (8, 9)), ("recruiter", (10, 12))]
    woods(H, name, {c for c in H.h if H.h[c] >= 9}, 2)
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", FLOOR)
    H.arena = (8, 11)


@plan("forest_shop_2", R, "shop", "The Three Giants", "dusk")
def three_giants(H, name, s):
    """The forest market under the three giants: three great trees stand in a triangle on their root mounds, the stalls in their
    shade and between their roots, the village's houses up the banks round them, lanterns on the stalls at dusk; the road threads
    between the giants. Tiers: the market floor (6), the root mounds (8), the banks (9-11)."""
    def rule(x, z):
        for cx, cz in ((6, 6), (16, 8), (8, 15)):
            if (x - cx) ** 2 + (z - cz) ** 2 < 7:
                return 8
        if x < 2.5 or x > 19.5:
            return 11
        return 9 if z > 18 or z < 2 else 6
    zones(H, name, rule, 0.9)
    path(H, [(11, 20), (11, 17), (12, 12), (11, 7), (11, 0)], [8, 6, 6, 6, 9])
    for x, z in ((6, 6), (16, 8), (8, 15)):
        giant(H, x, z)
    for model, x, z, yaw in (("c_house_low", 20, 14, 3), ("c_house_cot", 2, 10, 1), ("c_house_shop", 16, 18, 2), ("c_mw_hut", 4, 19, 2),
                             ("c_house_cot", 18, 2, 0)):
        house(H, model, x, z, yaw)
    hung(H, [("c_vb_bunting", 9, 9, 0), ("c_vb_bunting", 14, 12, 1)])
    wares(H, [("c_stall_bread", 9, 7, 1), ("c_stall_cloth", 14, 6, 3), ("c_stall_bread", 14, 14, 3), ("c_stall_cloth", 9, 12, 1),
              ("c_brazier", 13, 10, 0), ("c_f_crates", 10, 10, 0), ("c_f_casks", 15, 11, 0), ("c_cart", 5, 11, 0), ("c_well", 17, 12, 0),
              ("c_woodstack", 4, 14, 0), ("c_f_rack", 13, 16, 0)])
    s.interact += [("trader", (10, 8)), ("recruiter", (13, 13))]
    woods(H, name, {c for c in H.h if H.h[c] >= 9}, 2)
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", FLOOR)
    H.arena = (11, 10)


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
