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
    """The weir town (owner 2026-12-31 remake, from Pinterest: a tall timber watermill on its stone race, a river run between
    stacked houses, a mill yard of plank walks over the channels). The river is held back in a mill pond across the whole north
    of the town and pours over the weir in a long fall to the lower river; the road comes up from the south quays, turns west along
    them, crosses the river on the causeway, climbs onto the dam and walks its crest between the pond and the fall, then turns
    north between the two halves of the pond to the north lane. The mill stands on the east end
    of the dam, its wheel turning in the fall; the shop and a tall house face the street on the south bank over the quays.
    Tiers: the lower river (3), the quays (4), the south bank (5-6), the mill pond (7), the dam and the north bank (8-9)."""
    def rule(x, z):
        if z <= 1:
            return 9
        if z <= 9:
            return 8
        if z <= 13:
            return WET
        return 4 if z <= 15 else 5 if z <= 19 else 6
    zones(H, name, rule, 0.0)
    path(H, [(13, 25), (13, 18), (6, 16), (6, 9), (13, 9), (13, 0)], [6, 5, 4, 8, 8, 9])
    pond = [c for c in box(0, 2, 18, 5) if not 11 <= c[0] <= 15 and c not in H.way and c not in H.verge]
    for c in pond:
        H.h[c], H.skin[c] = 7, Blocks.STONE
    H.water.append((pond, "c_pc_water7"))
    for c in pond:
        if M.hsh(name, "lily", *c) % 5 == 0:
            H.fixed.append(("c_vb_lily", c[0], c[1], 8, M.hsh(name, "ly", *c) % 4))
    wet = water(H, name, [c for c in box(0, 10, 25, 13) if not 5 <= c[0] <= 7])
    for x in list(range(0, 5)) + list(range(8, 19)):                # the weir: the pond pours over its whole length
        H.fixed.append(("c_lv_fall4", x, 10, WET + 1, 0))
    for c in box(19, 2, 25, 9):                                        # the mill's island at the dam's east end
        H.h[c], H.skin[c] = 8, Blocks.STONE
    fixed(H, "c_mw_wheel", 21, 10, 0, lv=WET)
    piece(H, "c_mw_hut", 21, 7, 1)
    quays = {c for c in H.h if H.h[c] == 4}
    for c in quays:
        H.skin[c] = Blocks.STONE
    rails(H, quays | set(box(5, 10, 7, 14)) | {c for c in box(0, 9, 18, 9)} | {c for c in box(11, 2, 15, 8)} | set(box(19, 2, 25, 9)), wet | set(pond))
    gs_all(H, GS_MILL)
    bunting(H, 13, 18, 0)
    boats(H, [(3, 12, 1), (8, 11, 1), (17, 12, 1)])
    finish_town(H, name, TREES, {c for c in H.h if c[1] <= 1}, {c for c in H.h if H.h[c] == 6 and (c[0] <= 4 or c[0] >= 21)}, every=4)
    H.boulders = False
    H.arena = (13, 21)


GS_MILL = [
    ("c_gs_house_shop", 6, 20, 3, 5), ("c_gs_house_tall", 20, 18, 1, 5),       # doors to the street
    ("c_gs_stall_cloth", 17, 22, 0, 6), ("c_gs_well", 5, 24, 0, 6),
    ("c_gs_casks", 8, 14, 0, 4), ("c_gs_crates", 18, 14, 0, 4), ("c_gs_cart", 22, 3, 0, 8),
    ("c_gs_washing", 2, 23, 0, 6),
]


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
        ("c_gs_washing", 21, 22, 0, 6), ("c_gs_cart", 4, 23, 0, 6),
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
    """The harbour (owner 2026-12-31 remake, from Pinterest: a harbour basin in a river bend, a stone mole with boats moored both
    sides, a crane at its head, a market hall on the street above). The river swings in along the west and opens into a basin;
    a stone jetty runs out into it from the quay with the boats tied up either side and the crane swinging bales ashore at its
    head. The road comes up from the south market lane, runs the length of the quay past the jetty and climbs north. The shop
    and the smithy face the quay from the terrace above, the warehouse barn on the bluff over the north-east, the fish market
    on the south lane. Tiers: the river and basin (3), the quay and jetty (4), the market lane (5), the terrace (7), the bluff (10)."""
    def rule(x, z):
        if x <= 2 or (x <= 8 and 4 <= z <= 16):                           # owner 2027-01-01: a small basin, not a lake
            return WET
        if z >= 19:
            return 5
        if x <= 14:
            return 4
        return 10 if x >= 20 and z <= 8 else 7
    zones(H, name, rule, 0.0)
    jetty = set(box(3, 9, 8, 11))
    path(H, [(13, 25), (13, 19), (13, 6), (13, 0)], [5, 5, 4, 8])
    for c in jetty:
        H.h[c] = 4
    wet = water(H, name, [c for c in H.h if H.h[c] == WET and c not in jetty], lilies=0, reeds=False)
    quay = {c for c in H.h if H.h[c] == 4}
    for c in quay:
        H.skin[c] = Blocks.STONE
    rails(H, quay, wet)
    fixed(H, "c_rh_crane", 4, 10, 3, lv=4)
    block_rect(H, 3, 9, 5, 11)
    piece(H, "c_vb_barn", 22, 4, 2, 0)
    stair(H, (14, 13), (17, 13))                                      # up from the quay to the terrace
    stair(H, (19, 7), (22, 7))                                        # and on up to the bluff
    gs_all(H, GS_QUAY)
    boats(H, [(6, 7, 1), (6, 13, 1), (1, 21, 0), (1, 4, 0)])
    bunting(H, 13, 15, 0)
    s.interact += [("trader", (12, 13)), ("recruiter", (14, 21))]
    finish_town(H, name, TREES, {c for c in H.h if H.h[c] == 10 or (H.h[c] == 7 and c[0] >= 24)}, {c for c in H.h if H.h[c] == 5 and c[0] <= 10}, every=4)
    H.boulders = False
    H.arena = (13, 12)


GS_QUAY = [
    ("c_gs_house_shop", 17, 10, 1, 7),                          # doors to the quay
    ("c_gs_crates", 8, 10, 0, 4), ("c_gs_casks", 10, 12, 0, 4), ("c_gs_sacks", 11, 4, 0, 4),           # the jetty and quay
    ("c_gs_stall_cloth", 11, 15, 1, 4), ("c_gs_stall", 11, 1, 1, None),
    ("c_gs_anvil", 20, 14, 0, 7), ("c_gs_well", 21, 11, 0, 7), ("c_gs_cart", 23, 16, 0, 7),
    ("c_gs_washing", 6, 22, 0, 5), ("c_gs_stall", 17, 21, 0, 5), ("c_gs_stall_cloth", 21, 21, 0, 5), ("c_gs_table", 19, 24, 0, 5),
    ("c_gs_casks", 23, 24, 0, 5), ("c_gs_brazier", 16, 24, 0, 5), ("c_gs_logs", 22, 0, 0, 10),
]


FR.SIZES["river_shop_2"] = (26, 26)


@plan("river_shop_2", R, "shop", "The Fish Market")
def fish_market(H, name, s):
    """The fishers' market on the lagoon: the fishers' huts stand on stilts out in the water east of the road, their nets hung on
    poles, the market's stalls along the boardwalk quay where the boats come in; the shop and a cottage face the street from the
    west bank, gardens behind. Tiers: the lagoon (3), the boardwalk quay (5), the town (6), the north-west rise (7)."""
    def rule(x, z):
        if x > 19.5 and 3 < z < 21:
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
        ("c_gs_well", 9, 10, 0, 6), ("c_gs_cart", 9, 15, 0, 6), ("c_gs_logs", 9, 5, 0, 6),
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


FR.SIZES["river_campfire_1"] = (26, 26)   # owner 2027-01-01: the campfires at game scale, as the towns


@plan("river_campfire_1", R, "campfire", "The Ferry Landing")
def ferry_landing(H, name, s):
    """Travellers wait out the night for the ferry. The broad river fills the east of the room; the road comes up the west bank and
    bends down to the landing, where a plank stage runs out into the stream and the ferry lies moored on its rope, loaded for the
    morning crossing; the goods waiting for it are stacked on the shore. The camp is on the terrace above the landing round the
    fire, the ferryman's tall house over it on the north bank, the wooded bank behind; reeds and a far shore beyond the water.
    Tiers: the river (3), the far shore (4), the landing (5), the camp terrace (7), the ferryman's bank (9), the west wood (10)."""
    def rule(x, z):
        if x >= 21.5:
            return 5                                                   # the far shore (owner 2027-01-01: a narrow river, land you can walk)
        if x >= 17.5:
            return WET
        if x >= 13.5:
            return 5
        if x <= 3.5:
            return 10
        return 9 if z <= 6.5 else 7
    zones(H, name, rule, 1.0)
    path(H, [(13, 25), (13, 19), (14, 13), (13, 7), (13, 0)], [7, 6, 5, 7, 9])
    for c in box(15, 11, 18, 15):                                      # the plank stage out into the stream
        H.h[c], H.skin[c] = 5, Blocks.WOOD
    wet = water(H, name, [c for c in H.h if 18 <= c[0] <= 21 and c not in set(box(15, 11, 18, 15))], lilies=7)
    rails(H, set(box(15, 11, 18, 15)), wet)
    H.fixed.append(("c_gs_ferry", 20, 13, WET + 1, 0))
    for x, z in ((17, 10), (17, 16), (22, 11), (22, 15)):
        fixed(H, "c_ferrypost", x, z, 0)
    boats(H, [(20, 21, 1)])
    gs_all(H, [
        ("c_gs_house_tall", 8, 4, 0, 9),                                                             # the ferryman's house
        ("c_gs_spit", 8, 13, 0, 7), ("c_gs_bench", 8, 16, 0, 7), ("c_gs_bench", 5, 11, 1, 7),        # the camp round the fire
        ("c_gs_tent", 5, 20, 0, 7), ("c_gs_tent", 10, 20, 0, 7),
        ("c_gs_crates", 16, 18, 0, 5), ("c_gs_casks", 16, 8, 0, 5), ("c_gs_cart", 15, 22, 1, None),  # goods for the crossing
        ("c_gs_lantern", 11, 9, 0, 7),
    ])
    stair(H, (12, 14), (10, 14))
    s.interact.append(("shrine", (10, 13)))
    land = {c for c in H.h if free(H, c)}
    grove(H, name, {c for c in land if H.h[c] >= 9 and (c[0] <= 3 or c[0] >= 12)}, 3, TREES, "wd")
    H.pine_keep = 10 ** 6                                          # no rock pines: the banks carry the big trees
    H.arena = (11, 16)


FR.SIZES["river_campfire_2"] = (26, 26)


@plan("river_campfire_2", R, "campfire", "The Weir Mill")
def weir_mill(H, name, s):
    """Camp in the mill yard (owner 2027-01-01: no big sheets of water, the land must be walkable). A narrow mill stream comes
    down the west side in its stone channel, steps over a small weir by the mill and runs on south under a plank bridge; the
    great mill stands beside it with its wheel on the stream, sacks at the loft door. The land is terraces: the upper meadow
    behind the mill, the yard and the camp round the fire below it, the south meadow, the oak bank to the east. The road comes
    up from the south, bends east round the yard and climbs out north. Tiers: the stream (3, above the weir 7), the south
    meadow (5), the yard (7), the upper meadow (9), the west and east banks (8, 10)."""
    def rule(x, z):
        if 3 <= x <= 5:
            return 7 if z <= 9 else WET
        if x <= 2:
            return 9 if z <= 9 else 6
        if x >= 20.5:
            return 10
        if z <= 8.5:
            return 9
        return 5 if z >= 20.5 else 7
    zones(H, name, rule, 0.0)
    path(H, [(13, 25), (13, 21), (17, 17), (17, 9), (13, 5), (13, 0)], [5, 6, 7, 8, 9, 10])
    pond = [c for c in H.h if 3 <= c[0] <= 5 and c[1] <= 9]
    for c in pond:
        H.h[c], H.skin[c] = 7, Blocks.STONE
    H.water.append((pond, "c_pc_water7"))
    wet = water(H, name, [c for c in H.h if 3 <= c[0] <= 5 and c[1] >= 10 and c[1] != 17], lilies=0)
    for x in (3, 4, 5):
        H.fixed.append(("c_lv_fall4", x, 10, WET + 1, 0))             # the weir
        H.h[(x, 17)], H.skin[(x, 17)] = 6, Blocks.WOOD                # the plank bridge
    gs_all(H, [
        ("c_mill", 10, 12, 2, 7),                                                                        # the mill on the stream
        ("c_gs_sacks", 14, 14, 0, 7), ("c_gs_spit", 9, 18, 0, 7), ("c_gs_bench", 9, 20, 0, 7),            # the yard and the fire
        ("c_gs_tent", 22, 14, 3, None), ("c_gs_tent", 22, 21, 3, None), ("c_gs_cart", 17, 23, 0, None),
        ("c_gs_logs", 21, 5, 0, None), ("c_gs_crates", 13, 16, 0, 7),
    ])
    rails(H, {c for c in H.h if c[0] in (2, 6) and H.h[c] >= 6}, set(wet))
    stair(H, (10, 22), (10, 20))
    s.interact.append(("shrine", (12, 18)))
    land = {c for c in H.h if free(H, c)}
    grove(H, name, {c for c in land if H.h[c] >= 9 and (c[0] >= 20 or c[1] <= 3 or c[0] <= 2)}, 3, ("c_tree_broad", "c_tree_tall", "c_tree_young"), "bk")
    H.pine_keep = 10 ** 6
    H.arena = (13, 17)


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


# ------------------------------------------------------------- the rival camps at landmark size (owner 2027-01-01: "remake the rival camps")
from kinds_common import palisade   # noqa: E402

FR.SIZES["river_rival_1"] = (26, 26)


@plan("river_rival_1", R, "rival_camp", "The Moat Fort")
def motte_fort(H, name, s):
    """The rival's motte and bailey. A narrow moat runs across the south of the map; the road crosses it on planks and goes in
    under the stone gate tower in the palisade. Inside, the bailey: the rival's tents, fire and weapon racks round the yard, and
    in the north-west the motte, a steep round mound with the keep on top, a stair cut up its face. The bank behind is wooded.
    Tiers: the moat (3), the south meadow (5), the bailey (7), the north bank (10), the motte (12)."""
    motte = lambda x, z: (x - 7) ** 2 + (z - 8) ** 2 <= 12
    def rule(x, z):
        if z >= 21.5:
            return 5
        if z >= 19.5:
            return WET
        if z <= 2.5:
            return 10
        return 9 if x >= 17.5 and z <= 15.5 else 7                   # the raised east shelf of the bailey
    zones(H, name, rule, 0.0)
    for c in H.h:
        if motte(*c):
            H.h[c] = 12
    path(H, [(13, 25), (13, 22), (13, 19), (13, 3), (13, 0)], [5, 5, 7, 7, 10])
    for z in (20, 21):
        for x in (12, 13, 14):
            if (x, z) in H.way or (x, z) in H.verge:
                H.h[(x, z)], H.skin[(x, z)] = 6, Blocks.WOOD
    wet = water(H, name, [c for c in H.h if H.h[c] == WET], lilies=6)
    rails(H, {c for c in H.h if c[1] in (20, 21) and H.skin.get(c) == Blocks.WOOD}, wet)
    piece(H, "c_hy_keep", 7, 8, 2, 2)
    fixed(H, "c_gs_gatetower", 13, 18, 0, lv=7)
    block_rect(H, 10, 17, 11, 19)
    block_rect(H, 15, 17, 16, 19)
    palisade(H, [(x, 18) for x in range(0, 10)], 0)
    palisade(H, [(x, 18) for x in range(17, 26)], 0)
    stair(H, (7, 16), (7, 11))
    stair(H, (16, 9), (18, 9))
    gs_all(H, [
        ("c_gs_tent", 21, 5, 3, 9), ("c_gs_tent", 22, 11, 3, 9), ("c_gs_tent", 4, 15, 1, 7),                 # the rival's tents
        ("c_gs_spit", 10, 12, 0, 7), ("c_gs_bench", 10, 14, 0, 7), ("c_gs_weaponrack", 20, 14, 0, 9),
        ("c_gs_fallenarms", 9, 15, 0, 7), ("c_gs_crates", 18, 2, 0, None), ("c_gs_casks", 10, 4, 0, 7),
        ("c_gs_brazier", 11, 16, 0, 7), ("c_gs_brazier", 15, 16, 0, 7),
        ("c_gs_chevfrise", 8, 23, 0, 5), ("c_gs_chevfrise", 19, 23, 0, 5), ("c_gs_cart", 22, 24, 0, 5),
    ])
    hung(H, [("c_hk_banner", 12, 16, 2), ("c_hk_banner", 14, 16, 2), ("c_hk_banner", 9, 8, 1)])
    boats(H, [(5, 20, 1)])
    land = {c for c in H.h if free(H, c)}
    grove(H, name, {c for c in land if H.h[c] == 10}, 3, ("c_tree_broad", "c_tree_tall"), "nb")
    H.pine_keep = 10 ** 6
    H.boulders = False
    H.arena = (11, 9)


FR.SIZES["river_rival_2"] = (26, 26)


@plan("river_rival_2", R, "rival_camp", "The Sawmill Camp")
def sawmill_camp(H, name, s):
    """The rival has taken the sawmill. A mill stream comes in from the west, narrow in its stone channel, passes under the road
    on planks and turns the great sawmill's wheel on the east bank; the log yard south of it is the rival's camp, the logs they
    cut stacked into breastworks, their tents among the stacks, a timber gate on the road where it enters the yard. The wooded
    bank rises to the north. Tiers: the stream (3), the south meadow (5), the log yard (6), the mill bank (7), the north wood (10)."""
    def rule(x, z):
        if 10 <= z <= 11 and x <= 15:
            return WET
        if z <= 3.5:
            return 10
        if z <= 9.5:
            return 9 if x <= 8.5 else 7                                   # the stump knoll
        if x >= 17.5 and 13.5 <= z <= 19:
            return 8                                                      # the upper yard
        return 5 if z >= 21.5 else 6
    zones(H, name, rule, 0.0)
    path(H, [(13, 25), (13, 21), (13, 12), (13, 9), (13, 4), (13, 0)], [5, 6, 6, 7, 7, 10])
    for x in (12, 13, 14):
        for z in (10, 11):
            if (x, z) in H.way or (x, z) in H.verge:
                H.h[(x, z)], H.skin[(x, z)] = 6, Blocks.WOOD
    wet = water(H, name, [c for c in H.h if H.h[c] == WET], lilies=0)
    rails(H, {c for c in H.h if c[1] in (9, 12) and c[0] <= 15 and H.h[c] >= 6}, wet)
    piece(H, "c_gs_sawmill", 20, 8, 3, 3)
    fixed(H, "c_t_gate", 13, 20, 0, lv=6)
    palisade(H, [(x, 20) for x in range(0, 12)], 0)
    palisade(H, [(x, 20) for x in range(15, 26)], 0)
    gs_all(H, [
        ("c_gs_logs", 5, 14, 0, 6), ("c_gs_logs", 9, 17, 0, 6), ("c_gs_logs", 20, 17, 1, 8), ("c_gs_boards", 23, 14, 0, 8),
        ("c_gs_tent", 4, 17, 1, 6), ("c_gs_tent", 23, 23, 3, None), ("c_gs_spit", 16, 13, 0, 6), ("c_gs_weaponrack", 9, 14, 0, 6),
        ("c_gs_stump", 5, 6, 0, 9), ("c_gs_cart", 10, 6, 1, 7), ("c_gs_crates", 3, 8, 0, 9),
        ("c_gs_chevfrise", 7, 23, 0, 5), ("c_gs_chevfrise", 19, 23, 0, 5),
    ])
    hung(H, [("c_hk_banner", 11, 19, 2), ("c_hk_banner", 15, 19, 2)])
    stair(H, (16, 17), (18, 17))
    stair(H, (10, 4), (8, 4))
    for x in (3, 8):
        H.fixed.append(("c_gs_floatlog", x, 10, WET, 1))
    land = {c for c in H.h if free(H, c)}
    grove(H, name, {c for c in land if H.h[c] == 10}, 3, ("cliff_pine", "c_tree_tall", "c_tree_broad"), "nw")
    H.pine_keep = 10 ** 6
    H.boulders = False
    H.arena = (15, 15)


if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(PLANS)):
        make(n)
