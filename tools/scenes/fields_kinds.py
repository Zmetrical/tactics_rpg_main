"""Fields (Lavender Grove) junction, campfire, shop and rival camp rooms remade at landmark size (owner, 2026-12-31: "Landmark size"
for every room kind; picked ideas 1 and 2 of each kind; "pick the best" for the layouts). The room is the place, edge to edge
(docs/exploration/set_dressing_rules.md section 8). Blockout: plain masses. Slots in tools/scenes/showcase_slots.json.
Run: python tools/scenes/fields_kinds.py [name ...]
"""
import sys

from field_rooms import WX, D, S, M, MS, Blocks, _raise, _room, fit_faces
from cliff_rooms import _finish, _set, _box, _disc
from forest_rooms import _lad
from showcase import scatter_cover
from river_rooms import _masonry, _plant, _clutter, _merlons

G = 3                                                                        # the ground


def _base(skin_of=lambda c: Blocks.GRASS):
    h, skin = {}, {}
    for x in range(WX):
        for z in range(D):
            h[(x, z)], skin[(x, z)] = G, skin_of((x, z))
    return h, skin


def _ring(x0, z0, x1, z1):
    """The edge cells of a box."""
    return [c for c in _box(x0, z0, x1, z1) if c[0] in (x0, x1) or c[1] in (z0, z1)]


def _road(h, skin, z_cells, lv=G, sk=Blocks.DRY):
    _set(h, skin, [(x, z) for x in (10, 11, 12) for z in z_cells], lv, sk)


def _gable(extra, xs, z, eave, peak, kind=Blocks.STONE):
    """A gable end over row `z`: stepped from the eave up to the peak at the middle of `xs`."""
    mid = (xs[0] + xs[-1]) / 2
    for x in xs:
        for layer in range(eave + 1, int(peak - abs(x - mid) * 2) + 1):
            extra.append((x, layer, z, kind))


def _deck(extra, cells, lv, kind=Blocks.WOOD):
    extra += [(x, lv, z, kind) for x, z in cells]


def _interact(s, items):
    for kind, c in items:
        s.interact.append((kind, c))


def _house(s, model, x0, z0, x1, z1, yaw, lv=G):
    """An approved building model (village_1's houses, church) over its whole footprint, solid; centred on the footprint."""
    cells = [c for c in _box(x0, z0, x1, z1) if c in s.h]
    MS.solid(s, cells)
    MS._at(s, model, (x0 + x1) // 2, (z0 + z1) // 2, lv, yaw)
    s.taken |= set(cells)


def _stand(s, items, solid=True):
    """Single-tile story pieces: (model, x, z, yaw) on the ground or tier of their tile."""
    for model, x, z, yaw in items:
        c = (x, z)
        if c in s.taken or c in s.reserved or c not in s.h:
            continue
        MS._at(s, model, x, z, s.h[c], yaw)
        if solid:
            MS.solid(s, [c])
        s.taken.add(c)


def build_market_cross(name):
    """The Market Cross (junction_1, layout A; owner 2026-12-31: "push them more", the quality of the approved scenes). Where the roads
    meet, the market town raised a stepped stone mount and set its great cross on the top: three faced tiers climbing to the cross,
    a broad stair up from each road and up each flank, market stalls on the first tier, the town's houses and church closing the
    square, trees in its corners. Fight tiers: the square (3), tier one (5), tier two (8), tier three round the cross (10)."""
    m, s = _room(name, "junction", "The Market Cross")
    h, skin = _base()                                                                            # the green
    _set(h, skin, _box(3, 3, 19, 17), 5, Blocks.GRASS)                                           # tier one, a lawn
    _set(h, skin, _box(6, 6, 16, 14), 8, Blocks.STONE)                                           # tier two
    _set(h, skin, _box(7, 8, 15, 12), 10, Blocks.STONE)                                          # tier three
    for z, lv in ((2, 4), (18, 4), (7, 9), (13, 9)):
        _road(h, skin, [z], lv, Blocks.STONE)                                                    # the stairs north and south
    for x, lv in ((4, 6), (5, 7), (18, 6), (17, 7)):
        _set(h, skin, [(x, z) for z in (9, 10, 11)], lv, Blocks.STONE)                           # the flank stairs to tier two
    for c in [c for c in h if h[c] == G and (c[0] in (2, 20) or c[1] in (2, 18))]:
        skin[c] = Blocks.DRY                                                                     # the lane round the mount
    _road(h, skin, (0, 1, 19, 20), G, Blocks.DRY)
    b = _raise(h, skin)
    tiers = {c for c in h if h[c] >= 5}

    def dress():
        MS._at(s, "c_mc_cross", 11, 10, 10, 0)                                                  # the great cross
        MS.solid(s, _box(10, 9, 12, 11))
        s.taken |= set(_box(10, 9, 12, 11))
        for model, x0, z0, x1, z1, yaw in (("c_house_wide", 0, 0, 4, 2, 0), ("c_house_shop", 5, 0, 7, 2, 0), ("c_house_shop", 15, 0, 17, 2, 0),
                                          ("c_house_wide", 18, 0, 22, 2, 0), ("c_house_tall", 0, 4, 2, 8, 1), ("c_church", 0, 11, 2, 13, 1),
                                          ("c_house_smith", 20, 4, 22, 8, 3), ("c_house_tall", 20, 11, 22, 15, 3),
                                          ("c_house_cot", 0, 18, 2, 20, 2), ("c_house_cot", 20, 18, 22, 20, 2)):
            _house(s, model, x0, z0, x1, z1, yaw)
        _masonry(s, b, tiers, name)
        _stand(s, [("c_stall_bread", 4, 5, 2), ("c_stall_cloth", 7, 4, 2), ("c_stall_bread", 15, 4, 2), ("c_stall_cloth", 18, 5, 2),
                   ("c_stall_cloth", 4, 15, 0), ("c_stall_bread", 7, 16, 0), ("c_stall_cloth", 15, 16, 0), ("c_stall_bread", 18, 15, 0),
                   ("c_hk_banner", 6, 6, 0), ("c_hk_banner", 16, 6, 0), ("c_hk_banner", 6, 14, 2), ("c_hk_banner", 16, 14, 2),
                   ("c_well", 4, 19, 0), ("c_cart", 17, 19, 1), ("c_f_crates", 3, 2, 0), ("c_f_casks", 19, 2, 0), ("c_washing", 8, 19, 0),
                   ("c_tree_broad", 3, 0, 0), ("c_tree_broad", 19, 0, 1), ("c_tree_broad", 0, 16, 2), ("c_tree_young", 22, 16, 1)])
        _garden(s, name, _box(0, 9, 2, 10) + _box(20, 9, 22, 10))
        _greens(s, name)
        _flora(s, name, {c for c in tiers if h[c] > 5}, 5)
    _finish(m, s, b, h, skin, arena=(11, 15), r=2, dress=dress)


FACES = (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1))
FLORA = ("c_mr_weeds_a", "c_mr_weeds_b", "c_flowers_a", "c_gt_moss", "c_flowers_b")


def _timber(s, b, cells):
    """Braced timber framing on every bare side of `cells` (the approved belfry's walls)."""
    fit_faces(s, b, cells, lambda x, z, lo, k: "c_tn_brace%d" % k, top=30)


def _banks(s, h, cells):
    """Grassed earth faces (the approved lavender banks) down every drop from `cells` to a lower neighbour."""
    for c in sorted(cells):
        for (dx, dz), yaw in FACES:
            n = (c[0] + dx, c[1] + dz)
            if n in h and 0 < h[c] - h[n] <= 11:
                MS._at(s, "c_lv_face%d" % (h[c] - h[n]), c[0], c[1], h[c], yaw)


def _flora(s, name, cells, share=5):
    _stand(s, [(FLORA[M.hsh(name, "wd", *c) % 5], c[0], c[1], M.hsh(name, "wy", *c) % 4) for c in sorted(cells)
               if M.hsh(name, "wc", *c) % share == 0], solid=False)


def _boards(s, cells, lv, rails=True):
    """A timber walk at `lv` over `cells` (decks): boards, and rope rails on every open edge."""
    for c in sorted(cells):
        MS._at(s, "c_board", c[0], c[1], lv, 0)
        if rails:
            for (dx, dz), yaw in (((1, 0), 1), ((-1, 0), 3)):
                if (c[0] + dx, c[1] + dz) not in cells and s.h.get((c[0] + dx, c[1] + dz), 0) < lv - 2:
                    MS._at(s, "c_fo_rail", c[0], c[1], lv, yaw)


def _rim(s, name, cells, trees=("c_tree_broad", "c_tree_young", "c_tree_tall"), every=3):
    """Trees round the room's edge, outside its walls."""
    _stand(s, [(trees[M.hsh(name, "rt", *c) % len(trees)], c[0], c[1], M.hsh(name, "ry", *c) % 4) for c in sorted(cells)
               if M.hsh(name, "rc", *c) % every == 0])


def _garden(s, name, cells, crop="c_lv_wheat"):
    """A cottage plot as in the town scenes: crop rows over `cells`, a fence round its open edges, a hive or two."""
    cells = [c for c in cells if c in s.h and c not in s.taken and c not in s.reserved and c not in s.road]
    edge = [c for c in cells if any((c[0] + dx, c[1] + dz) not in cells for dx, dz in M.DIRS.values())]
    for c in sorted(cells):
        model = "c_fence" if c in edge and M.hsh(name, "fe", *c) % 3 else crop
        MS._at(s, model, c[0], c[1], s.h[c], M.hsh(name, "gy", *c) % 2)
        s.taken.add(c)


def _hedges(s, name, cells):
    """Low drystone walls along `cells` (the town scenes' field walls), broken here and there."""
    for c in sorted(cells):
        if c in s.taken or c in s.reserved or c in s.road or M.hsh(name, "hw", *c) % 5 == 0:
            continue
        MS._at(s, "c_cm_wall", c[0], c[1], s.h[c], 1 if c[0] in (0, 22) else 0)
        MS.solid(s, [c])


def _greens(s, name, trees=8):
    """The town scenes' finish: ferns and pines against walls, a few trees, grass and flowers strewn over the free ground."""
    free = sorted(c for c in s.h if c not in s.taken and c not in s.reserved and c not in s.road and s.surfaces.get(c) == "grass")
    for c in free:
        k = M.hsh(name, "gn", *c) % 40
        if k < 2:
            _stand(s, [(("cliff_pine", "c_tree_young", "c_tree_broad")[M.hsh(name, "gt", *c) % 3], c[0], c[1], M.hsh(name, "gty", *c) % 4)])
        elif k < 6:
            _stand(s, [(("c_wf_ferns", "c_fern", "c_flowers_a", "c_flowers_b")[k - 2], c[0], c[1], M.hsh(name, "gfy", *c) % 4)], solid=False)
    scatter_cover(s, grass_share=0.2)


def build_coaching_inn(name):
    """The Coaching Inn (junction_2; owner 2026-12-31 "push them more", the approved quality). The great inn where the roads meet fills
    the room: the timbered inn itself (the village's inn) along the east with a gallery walk before its upper rooms, the stable barn
    along the west with its hay loft, the walled yard between them with the road through it, a gatehouse at each end, the inn's
    garden terrace and well in the north-west. Fight tiers: the yard (3), the garden terrace (5), the walls (6), the gallery (8), the
    hay loft (8)."""
    m, s = _room(name, "junction", "The Coaching Inn")
    h, skin = _base(lambda c: Blocks.DRY)
    edge = [c for c in _ring(0, 0, 22, 20) if not 10 <= c[0] <= 12]
    for c in h:
        if not (8 <= c[0] <= 13 or 14 <= c[0] <= 21 and 5 <= c[1] <= 15):
            skin[c] = Blocks.GRASS                                                               # the inn's green and gardens
    _set(h, skin, _box(1, 1, 6, 5), 5, Blocks.GRASS)                                             # the garden terrace
    _set(h, skin, [(7, z) for z in (3, 4)], 4, Blocks.STONE)
    gallery = _box(12, 5, 13, 15)
    loft = _box(1, 8, 7, 9)
    extra = []
    _deck(extra, gallery, 8)
    _deck(extra, loft, 8)
    b = _raise(h, skin, extra)

    def dress():
        _house(s, "c_vb_inn", 14, 5, 21, 15, 3)                                                  # the inn, front to the yard
        _house(s, "c_vb_barn", 1, 10, 6, 17, 1)                                                  # the stable barn
        _hedges(s, name, edge)
        _garden(s, name, _box(14, 17, 21, 19))
        _garden(s, name, _box(1, 18, 6, 19))
        _banks(s, h, _box(1, 1, 6, 5))
        _boards(s, set(gallery), 8)
        _boards(s, set(loft), 8)
        _lad(s, "c_lad_3_8", (11, 9), G, (1012, 9))
        _lad(s, "c_lad_3_8", (8, 8), G, (1007, 8))
        _stand(s, [("c_well", 3, 3, 0), ("c_tree_broad", 1, 1, 0), ("c_tree_young", 5, 1, 2), ("c_flowers_a", 2, 4, 0), ("c_flowers_b", 4, 2, 1),
                   ("c_cart", 8, 14, 0), ("c_cart", 14, 17, 1), ("c_bh_hay", 7, 11, 0), ("c_bh_hay", 7, 16, 2), ("c_f_casks", 13, 4, 0),
                   ("c_f_crates", 13, 17, 0), ("c_sign_tavern", 13, 3, 1), ("c_f_sacks", 8, 18, 0), ("c_woodstack", 20, 17, 0),
                   ("c_f_casks", 21, 17, 0), ("c_hk_banner", 9, 18, 2), ("c_hk_banner", 13, 18, 2)])
        _greens(s, name)
    _finish(m, s, b, h, skin, arena=(10, 11), r=2, dress=dress)


def build_threshing_barn(name):
    """The Threshing Barn (campfire_1; "push them more"). Travellers sleep in a great timbered barn whose roof fell in on its east side:
    its braced gables tower over the doors where the road goes in and out, rafters still stand broken over the fallen half, the fire
    burns on the threshing floor among bedrolls and packs, hay is heaped on the west loft; outside, a strip of field and the farm's
    trees. Fight tiers: the floor (3), the fallen roof (4-6), the broken walls (6-10), the loft (8)."""
    m, s = _room(name, "campfire", "The Threshing Barn")
    h, skin = _base()
    shell = _ring(2, 2, 20, 18)
    _set(h, skin, shell, 12, Blocks.WOOD)
    for c in shell:
        if c[0] >= 13:
            h[c] = 6 + 2 * (M.hsh(name, "ew", c[0] // 2, c[1] // 2) % 3)                         # the east walls broken
    _set(h, skin, _box(3, 3, 19, 17), G, Blocks.DRY)                                             # the threshing floor
    heaps = [c for c in _box(14, 4, 19, 16) if M.hsh(name, "hp", c[0] // 2, c[1] // 2) % 3]
    for c in heaps:
        h[c], skin[c] = 4 + M.hsh(name, "hh", c[0] // 2, c[1] // 2) % 3, Blocks.WOOD              # the fallen roof
    _road(h, skin, range(0, 4))
    _road(h, skin, range(17, 21))
    loft = _box(3, 4, 6, 16)
    extra = []
    _deck(extra, loft, 8)
    for z in (2, 18):
        _gable(extra, list(range(2, 13)), z, 12, 20, Blocks.WOOD)
        extra += [(x, lv, z, Blocks.WOOD) for x in (9, 13) for lv in range(4, 12)]
    extra += [(x, lv, z, Blocks.WOOD) for x in (10, 11, 12) for z in (2, 18) for lv in range(8, 13)]
    b = _raise(h, skin, extra)
    walls = set(shell) - {c for c in shell if h[c] == G}

    def dress():
        _timber(s, b, walls)
        _boards(s, set(loft), 8, rails=False)
        _lad(s, "c_lad_3_8", (7, 10), G, (1006, 10))
        for c in sorted(heaps):
            if c not in s.taken:
                MS._at(s, ("c_ab_beam", "c_dam_rubble", "c_bh_hay")[M.hsh(name, "fr", *c) % 3], c[0], c[1], h[c], M.hsh(name, "fy", *c) % 4)
                s.taken.add(c)
        for x in (14, 17, 20):                                                                    # the rafters left standing
            for z in (2, 18):
                MS._at(s, "c_dv_beam", x, z, h[(x, z)], 0)
        _stand(s, [("c_wt_ashes", 10, 10, 0), ("c_t_hidetent", 8, 6, 1), ("c_gq_tent", 8, 14, 0), ("c_f_sacks", 12, 7, 0),
                   ("c_woodstack", 12, 13, 0), ("c_bh_hay", 4, 6, 0), ("c_bh_hay", 5, 12, 1), ("c_bh_hay", 4, 15, 2), ("c_cart", 9, 16, 0),
                   ("c_f_casks", 12, 4, 0)])
        _stand(s, [("c_bh_hay", x, z, M.hsh(name, "lh", x, z) % 4) for x, z in loft if M.hsh(name, "lc", x, z) % 3 == 0], solid=False)
        _interact(s, [("shrine", (8, 10))])
        outside = {c for c in h if (c[0] <= 1 or c[0] >= 21 or c[1] <= 1 or c[1] >= 19) and c not in s.reserved and not 9 <= c[0] <= 13}
        _rim(s, name, outside, every=5)
        _flora(s, name, outside, 3)
    _finish(m, s, b, h, skin, arena=(10, 10), r=2, dress=dress)


def build_rickyard(name):
    """The Rickyard (campfire_2; "push them more"). The great farm's rickyard: the harvest stands in towering ricks round the walls,
    the two biggest built a second storey high, the granary on its staddles in the middle with the travellers' fire under its eaves,
    carts and pitchforks left about; trees and the wheat field outside the wall. Fight tiers: the yard (3), the wall (5), the ricks
    (8), the big ricks (12)."""
    m, s = _room(name, "campfire", "The Rickyard")
    h, skin = _base()
    wall = [c for c in _ring(1, 1, 21, 19) if not 10 <= c[0] <= 12]
    _set(h, skin, wall, 5, Blocks.STONE)
    _set(h, skin, _box(2, 2, 20, 18), G, Blocks.DRY)
    ricks = [_box(3, 3, 6, 6), _box(16, 3, 19, 6), _box(3, 14, 6, 17), _box(16, 14, 19, 17), _box(3, 9, 5, 11), _box(17, 9, 19, 11)]
    for r in ricks:
        _set(h, skin, r, 8, Blocks.DRY)
    tops = _box(17, 4, 18, 5) + _box(4, 15, 5, 16)
    _set(h, skin, tops, 12, Blocks.DRY)
    _road(h, skin, (0, 1, 19, 20))
    b = _raise(h, skin)
    rick = {c for r in ricks for c in r}

    def dress():
        _masonry(s, b, set(wall), name)
        _timber(s, b, rick)
        _stand(s, [("c_bh_hay", c[0], c[1], M.hsh(name, "rh", *c) % 4) for c in sorted(rick) if M.hsh(name, "rk", *c) % 2 == 0], solid=False)
        for low, high in (((7, 5), (6, 5)), ((15, 5), (16, 5)), ((7, 15), (6, 15)), ((15, 15), (16, 15)), ((6, 10), (5, 10)), ((16, 10), (17, 10))):
            _lad(s, "c_lad_3_8", low, G, high)
        _lad(s, "c_lad_8_12", (16, 4), 8, (17, 4))
        _lad(s, "c_lad_8_12", (6, 16), 8, (5, 16))
        _house(s, "c_wm_granary", 10, 8, 12, 10, 0)
        _stand(s, [("c_wt_ashes", 11, 12, 0), ("c_t_hidetent", 9, 14, 1), ("c_gq_tent", 13, 14, 3), ("c_cart", 8, 6, 1), ("c_gq_cart", 14, 7, 0),
                   ("c_ct_hay", 8, 17, 0), ("c_ct_hay", 14, 17, 1), ("c_woodstack", 13, 11, 0), ("c_f_sacks", 9, 11, 0), ("c_bh_fence", 7, 12, 0)])
        _interact(s, [("shrine", (8, 10))])
        outside = {c for c in h if (c[0] == 0 or c[0] == 22 or c[1] == 0 or c[1] == 20) and not 9 <= c[0] <= 13}
        _rim(s, name, outside, every=4)
        _flora(s, name, {c for c in h if h[c] == G and c not in s.road}, 8)
    _finish(m, s, b, h, skin, arena=(11, 15), r=1, dress=dress)


def build_fair_field(name):
    """The Fair Field (shop_1; "push them more"). The summer fair in its walled field: a grandstand gallery along the north wall
    looking down on the players' stage, pavilions and stalls in rows, the smith's forge and house in the north-east, banners on the
    gates; trees round the wall. Fight tiers: the field (3), the stage (5), the wall (5), the grandstand (8), the smithy (12)."""
    m, s = _room(name, "shop", "The Fair Field")
    h, skin = _base()
    edge = [c for c in _ring(1, 1, 21, 19) if not 10 <= c[0] <= 12]
    _set(h, skin, _box(9, 9, 13, 11), 5, Blocks.WOOD)                                            # the stage
    _set(h, skin, [(x, 12) for x in (10, 11, 12)], 4, Blocks.WOOD)
    _road(h, skin, (0, 1, 19, 20))
    _road(h, skin, range(2, 9), G, Blocks.DRY)
    _road(h, skin, range(13, 19), G, Blocks.DRY)
    stand = _box(2, 2, 8, 3) + _box(14, 2, 15, 3)
    extra = []
    _deck(extra, stand, 8)
    b = _raise(h, skin, extra)

    def dress():
        _timber(s, b, set(_box(9, 9, 13, 12)))
        _garden(s, name, _box(2, 14, 5, 18))
        _garden(s, name, _box(17, 15, 20, 18))
        _house(s, "c_house_smith", 17, 2, 19, 6, 3)
        _boards(s, set(stand), 8)
        _lad(s, "c_lad_3_8", (5, 4), G, (1005, 3))
        _lad(s, "c_lad_3_8", (14, 4), G, (1014, 3))
        _stand(s, [("c_vb_stage", 11, 10, 0)], solid=False)
        _stand(s, [("c_lv_pavilion", 4, 8, 1), ("c_lv_pavilion", 18, 13, 3), ("c_tn_pavilion", 4, 15, 0), ("c_tn_pavilion", 17, 9, 0),
                   ("c_stall_bread", 7, 7, 1), ("c_stall_cloth", 7, 13, 1), ("c_stall_bread", 15, 13, 3), ("c_stall_cloth", 15, 7, 3),
                   ("c_stall_cloth", 7, 17, 0), ("c_stall_bread", 15, 17, 0), ("c_smithy_front", 16, 7, 0), ("c_f_anvil", 18, 7, 0),
                   ("c_f_rack", 20, 8, 3), ("c_hk_banner", 9, 18, 2), ("c_hk_banner", 13, 18, 2), ("c_hk_banner", 9, 2, 0), ("c_hk_banner", 13, 2, 0),
                   ("c_cart", 3, 11, 0), ("c_well", 19, 16, 0), ("c_f_casks", 3, 17, 0), ("c_f_crates", 19, 11, 0)])
        _interact(s, [("trader", (11, 14)), ("recruiter", (8, 10))])
        _greens(s, name)
    _finish(m, s, b, h, skin, arena=(11, 15), r=2, dress=dress)


def build_tithe_market(name):
    """The Tithe Barn Market (shop_2; "push them more"). The abbey's stone tithe barn fills the west, its whole east side open on an
    arcade: stalls stand inside under the loft and spill out across the walled yard; the smith's house in the south-east, carts
    and sacks of the tithe everywhere. Fight tiers: the yard (3), the barn floor (3), the loft (8), the wall (5), the barn's walls."""
    m, s = _room(name, "shop", "The Tithe Barn Market")
    h, skin = _base(lambda c: Blocks.DRY if c[0] <= 9 or (13 <= c[0] <= 16 and 4 <= c[1] <= 14) else Blocks.GRASS)
    wall = []
    barn = _ring(2, 2, 9, 18)
    _set(h, skin, barn, 14, Blocks.STONE)
    _set(h, skin, _box(3, 3, 8, 17), G, Blocks.STONE)
    arcade = [(9, z) for z in range(3, 18) if z % 3]
    _set(h, skin, arcade, G, Blocks.STONE)
    _road(h, skin, (0, 1, 19, 20))
    loft = _box(3, 3, 4, 17)
    extra = []
    _deck(extra, loft, 8)
    extra += [(9, lv, z, Blocks.STONE) for z, lv0 in [(z, 9) for z in range(3, 18) if z % 3] for lv in range(lv0, 15)]
    for z in (2, 18):
        _gable(extra, list(range(2, 10)), z, 14, 22)
    b = _raise(h, skin, extra)
    stone = {c for c in barn if h[c] == 14} | set(wall)

    def dress():
        _masonry(s, b, stone, name, top=32)
        _boards(s, set(loft), 8, rails=False)
        _lad(s, "c_lad_3_8", (5, 10), G, (1004, 10))
        _house(s, "c_house_smith", 18, 14, 20, 18, 3)
        _stand(s, [("c_stall_bread", 6, 5, 1), ("c_stall_cloth", 6, 9, 1), ("c_stall_bread", 6, 13, 1), ("c_stall_cloth", 7, 16, 1),
                   ("c_stall_cloth", 14, 5, 3), ("c_stall_bread", 14, 9, 3), ("c_stall_cloth", 14, 13, 3), ("c_stall_bread", 17, 6, 0),
                   ("c_stall_cloth", 19, 9, 3), ("c_cart", 16, 11, 0), ("c_gq_cart", 12, 16, 1), ("c_f_sacks", 13, 3, 0), ("c_f_sacks", 8, 4, 0),
                   ("c_f_casks", 20, 3, 0), ("c_f_crates", 15, 17, 0), ("c_well", 17, 3, 0), ("c_f_anvil", 17, 13, 0), ("c_hk_banner", 9, 18, 2),
                   ("c_hk_banner", 13, 18, 2)])
        _stand(s, [("c_bh_hay", x, z, M.hsh(name, "lh", x, z) % 4) for x, z in loft if M.hsh(name, "lc", x, z) % 3 == 0], solid=False)
        _interact(s, [("trader", (11, 8)), ("recruiter", (12, 13))])
        outside = {c for c in h if (c[0] == 0 or c[0] == 22 or c[1] == 0 or c[1] == 20) and not 9 <= c[0] <= 13}
        _rim(s, name, outside, every=4)
        _garden(s, name, _box(20, 1, 22, 11))
        _garden(s, name, _box(14, 18, 17, 19))
        _greens(s, name)
    _finish(m, s, b, h, skin, arena=(12, 10), r=2, dress=dress)


def build_taken_manor(name):
    """The Taken Manor (rival_camp_1; "push them more"). The rival has seized a walled stone manor: the hall and its tall tower fill
    the north, the hall's front fallen open so its upper floor looks down on the courtyard where the rival's tents, fire and weapon
    racks stand under their banners; the road comes in at the gatehouse and leaves by the arch under the hall. Fight tiers: the
    courtyard (3), the hall floor (8), the wall (7), the gatehouse (12), the tower (22)."""
    m, s = _room(name, "rival_camp", "The Taken Manor")
    h, skin = _base(lambda c: Blocks.DRY)
    wall = [c for c in _ring(1, 1, 21, 19) if not 10 <= c[0] <= 12]
    _set(h, skin, wall, 7, Blocks.STONE)
    _set(h, skin, _box(2, 2, 20, 4), 16, Blocks.STONE)                                           # the hall's back wall
    _set(h, skin, _box(2, 5, 20, 8), G, Blocks.STONE)
    _set(h, skin, _box(16, 2, 20, 6), 22, Blocks.STONE)                                          # the tower
    _set(h, skin, [(x, 8) for x in (2, 6, 14)], 12, Blocks.STONE)                                # stubs of the fallen front
    gate = _box(9, 18, 9, 20) + _box(13, 18, 13, 20)
    _set(h, skin, gate, 12, Blocks.STONE)
    _road(h, skin, range(0, 9))
    _road(h, skin, range(18, 21))
    floor = _box(2, 5, 8, 7) + _box(13, 5, 15, 7)
    extra = []
    _deck(extra, floor, 8)
    extra += [(x, lv, z, Blocks.STONE) for x in (10, 11, 12) for z in range(2, 5) for lv in range(8, 17)]
    extra += [(x, lv, z, Blocks.STONE) for x in (10, 11, 12) for z in (18, 19, 20) for lv in range(8, 13)]
    b = _raise(h, skin, extra)
    stone = {c for c in h if skin[c] == Blocks.STONE and h[c] > G}

    def dress():
        _masonry(s, b, stone, name, top=32)
        _merlons(s, s.h, set(wall) | set(gate) | set(_box(16, 2, 20, 6)), {c for c in h if c not in stone}, name)
        _boards(s, set(floor), 8)
        _lad(s, "c_lad_3_8", (5, 8), G, (1005, 7))
        _lad(s, "c_lad_3_8", (14, 8), G, (1014, 7))
        _stand(s, [("c_gq_tent", 4, 12, 1), ("c_gq_tent", 8, 15, 0), ("c_t_hidetent", 16, 12, 3), ("c_gq_tent", 15, 16, 0), ("c_t_hidetent", 4, 16, 1),
                   ("c_wt_ashes", 11, 13, 0), ("c_f_rack", 7, 11, 1), ("c_f_rack", 18, 15, 3), ("c_cw_stakes", 3, 10, 1), ("c_cw_stakes", 19, 10, 3),
                   ("c_hk_banner", 2, 9, 1), ("c_hk_banner", 20, 9, 3), ("c_hk_banner", 9, 17, 2), ("c_hk_banner", 13, 17, 2),
                   ("c_cart", 18, 18, 0), ("c_f_crates", 3, 18, 0), ("c_f_casks", 7, 18, 0), ("c_woodstack", 15, 9, 0), ("c_f_sacks", 6, 9, 0)])
        outside = {c for c in h if (c[0] == 0 or c[0] == 22 or c[1] == 0 or c[1] == 20) and not 9 <= c[0] <= 13}
        _rim(s, name, outside, every=4)
        _flora(s, name, {c for c in h if h[c] == G and c not in s.road}, 7)
    _finish(m, s, b, h, skin, arena=(11, 11), r=2, dress=dress)


def build_ring_fort(name):
    """The Ring Fort (rival_camp_2; "push them more"). An old earth ring in the fields, its grassed bank crowned with the rival's new
    palisade: hide tents and a fire round the yard, a mound in the middle carrying the timber banner tower, watch houses over the
    gates where the road cuts through the bank, the ditch and the fields outside. Fight tiers: the ditch (1), the yard (4), the bank
    (8), the mound (8), the tower top (14)."""
    m, s = _room(name, "rival_camp", "The Ring Fort")
    h, skin = _base()
    _set(h, skin, list(h), 1, Blocks.GRASS)
    bank = [c for c in _box(1, 1, 21, 19) if not (4 <= c[0] <= 18 and 4 <= c[1] <= 16)]
    _set(h, skin, bank, 8, Blocks.GRASS)
    _set(h, skin, _box(4, 4, 18, 16), 4, Blocks.DRY)
    mound = _box(9, 8, 13, 12)
    _set(h, skin, mound, 8, Blocks.GRASS)
    tower = _box(10, 9, 12, 11)
    _set(h, skin, tower, 14, Blocks.WOOD)
    _road(h, skin, range(0, 4), 4)
    _road(h, skin, range(17, 21), 4)
    gates = _box(9, 1, 9, 3) + _box(13, 1, 13, 3) + _box(9, 17, 9, 19) + _box(13, 17, 13, 19)
    _set(h, skin, gates, 12, Blocks.WOOD)                                                        # the gate towers
    b = _raise(h, skin)

    def dress():
        _timber(s, b, set(tower) | set(gates))
        inner = [c for c in bank if any(h.get((c[0] + dx, c[1] + dz)) == 4 for (dx, dz), _ in FACES)]
        _stand(s, [("c_cw_stakes", c[0], c[1], next(y for (dx, dz), y in FACES if h.get((c[0] + dx, c[1] + dz)) == 4)) for c in inner
                   if c not in gates and M.hsh(name, "pz", *c) % 3], solid=False)
        _stand(s, [("c_hk_banner", 9, 1, 0), ("c_hk_banner", 13, 1, 0), ("c_hk_banner", 9, 19, 2), ("c_hk_banner", 13, 19, 2)], solid=False)
        MS._at(s, "c_hk_banner", 11, 10, 14, 0)
        _lad(s, "c_lad_4_8", (8, 10), 4, (9, 10))
        _lad(s, "c_lad_4_8", (4, 10), 4, (3, 10))
        _lad(s, "c_lad_4_8", (18, 10), 4, (19, 10))
        _lad(s, "c_lad_8_14", (11, 12), 8, (11, 11))
        _stand(s, [("c_t_hidetent", 6, 6, 1), ("c_t_hidetent", 16, 6, 3), ("c_gq_tent", 6, 14, 1), ("c_gq_tent", 16, 14, 3), ("c_t_hidetent", 7, 10, 0),
                   ("c_wt_ashes", 14, 10, 0), ("c_f_rack", 15, 8, 3), ("c_f_crates", 5, 9, 0), ("c_f_sacks", 17, 12, 0), ("c_woodstack", 8, 5, 0),
                   ("c_cart", 14, 15, 1), ("c_hk_banner", 10, 4, 0), ("c_hk_banner", 12, 16, 2)])
        ditch = {c for c in h if h[c] == 1}
        _rim(s, name, ditch, trees=("c_tree_broad", "c_tree_young", "c_tree_dead"), every=4)
        _flora(s, name, set(bank) | ditch, 4)
    _finish(m, s, b, h, skin, arena=(11, 15), r=1, dress=dress)


BUILDERS = {"fields_junction_1": build_market_cross, "fields_junction_2": build_coaching_inn,
            "fields_campfire_1": build_threshing_barn, "fields_campfire_2": build_rickyard,
            "fields_shop_1": build_fair_field, "fields_shop_2": build_tithe_market,
            "fields_rival_1": build_taken_manor, "fields_rival_2": build_ring_fort}

# ------------------------------------------------------------------ the shops as towns (owner 2026-12-31: "its a town", like the village scenes)
import field_rooms as FR   # noqa: E402
from kinds_common import gs, box, beds, orchard   # noqa: E402
import straight_roads as SR   # noqa: E402


def _town_house(H, model, x, z, yaw=0):
    """A village house on a levelled 3 x 3 plot, as the village scenes set them."""
    lv = H.h[(x, z)]
    for c in ((x + dx, z + dz) for dx in (-1, 0, 1) for dz in (-1, 0, 1)):
        if c in H.h and c not in H.way and c not in H.verge:
            H.h[c] = lv
            H.block.append(c)
    SR.on(H, model, x, z, lv, 3, yaw)


def _wares(H, name, items):
    for model, x, z, yaw in items:
        if FR.free(H, (x, z)):
            H.props.append((model, x, z, yaw))


FR.SIZES["fields_shop_1"] = (26, 26)   # owner 2026-12-31: "bigger map", two houses


@FR.plan("fields_shop_1", "shop", "The Fair Field")
def fair_town(H, name, s):
    """The Fair Field as a town (owner: "shop does not need wall its a town"), rebuilt with the game-scale houses and props
    on a village-size map (owner 2026-12-31: bigger map, two houses, the shop counted, red roofs only). Fair day in a hill town: the road comes in under the
    bunting from the south lane, climbs past the fair green with its maypole and pavilions, loops round the cloth stall and up
    the street to the market hall on the top terrace; the church tower and its garden stand over the north-east, the shop
    on the street below them, a cottage on the east bank. Tiers: the south lane (4), the fair green (6),
    the east bank (8), the street houses (10), the market terrace (12), the church yard (14)."""
    for x, z in FR.all_cells(name):
        xb, zb = x + 1.5 * FR.nz(name, "xb", x, z), z + 1.5 * FR.nz(name, "zb", x, z)
        if zb >= 22.5:
            lv = 4                                                     # the south lane and its gardens
        elif xb < 11.5 and zb >= 12.5:
            lv = 6                                                     # the fair green
        elif xb < 11.5:
            lv = 12                                                    # the market terrace
        elif zb < 7.5 and xb > 14.5:
            lv = 14                                                    # the church yard
        elif xb > 20.5 and zb >= 14.5:
            lv = 8                                                     # the east bank
        else:
            lv = 10
        H.h[(x, z)] = lv
    H.h = FR.merge(H.h, set())
    FR.path(H, [(13, 25), (13, 22), (19, 22), (19, 14), (13, 14), (13, 0)], [4, 4, 6, 9, 10, 13])
    for x in range(1, 12):                                             # the green and the market terrace levelled
        for z in range(13, 23):
            if (x, z) not in H.way and (x, z) not in H.verge:
                H.h[(x, z)] = 6
        for z in range(1, 12):
            if (x, z) not in H.way and (x, z) not in H.verge:
                H.h[(x, z)] = 12
    FR.fixed(H, "c_vb_market", 6, 4, 0)                                # the market hall, 9 x 7
    SR.block_rect(H, 2, 1, 10, 7)
    for model, x, z in (("c_vb_maypole", 6, 18), ("c_vb_pavred", 2, 15), ("c_vb_pavblue", 10, 15), ("c_vb_pavgold", 2, 21)):
        FR.fixed(H, model, x, z, 0)
        SR.block_rect(H, x - 1, z - 1, x + 1, z + 1)
    for c in H.h:
        if 1 <= c[0] <= 11 and 13 <= c[1] <= 22 and 5 <= (c[0] - 6) ** 2 + (c[1] - 18) ** 2 <= 10 and c not in H.block:
            H.skin[c] = Blocks.DRY                                     # the dancers' ring
    SR.stair(H, (12, 21), (10, 21))                                    # the lane up onto the green
    SR.stair(H, (12, 11), (10, 11))
    for c in box(15, 6, 25, 7) + box(20, 0, 20, 5) + box(20, 0, 25, 0):   # a back lane round the church yard
        H.h[c] = 12
    for c in box(20, 22, 25, 25):                                      # the lane runs on under the east bank
        H.h[c] = 4
    for model, x, z, yaw, lv in GS_FAIR:
        gs(H, model, x, z, yaw, lv, slack=0.3 if model in ("c_gs_stall", "c_gs_stall_cloth", "c_gs_well") else 0.45)
    for px in (11, 15):                                                # the bunting over the way in, its poles in the lane
        H.block.append((px, 23))
    H.fixed.append(("c_gs_bunting", 13, 23, H.h[(13, 23)], 0))
    s.interact.append(("trader", (6, 11)))
    s.interact.append(("recruiter", (15, 20)))
    land = {c for c in H.h if FR.free(H, c)}
    FR.grove(H, name, {c for c in land if c[0] == 0 and 13 <= c[1] <= 22}, 1, ("c_tree_young", "c_vb_fruittree"), "edge")
    FR.grove(H, name, {c for c in land if c[0] >= 20 and H.h[c] in (8, 10) and M.hsh(name, "tg", *c) % 3 == 0}, 3,
             ("c_tree_broad", "c_tree_young", "c_vb_fruittree"), "tw")
    FR.crops(H, name, {c for c in land if H.h[c] == 4 and (c[0] <= 9 or c[0] >= 17)})
    H.tidy = True
    beds(H, name, ("c_flowers_a", "c_flowers_b"), ("c_wf_ferns", "c_fern"))
    H.arena = (6, 14)


# the Fair Field's game-scale pieces: (model, x, z, yaw, level or None for the plot's own). Two houses, the shop and the
# cottage (owner: the shop counts as one); the church tower, the market hall and the fair are its other structures
GS_FAIR = [
    ("c_gs_church", 23, 3, 0, 14),                                             # the church yard: the tower,
    ("c_gs_arbour", 17, 2, 1, 14), ("c_gs_shrine", 17, 5, 1, 14),              # its garden arbour and a shrine on the street
    ("c_gs_graves", 23, 6, 0, 12), ("c_gs_lantern", 21, 6, 0, 12),             # the graves along the back lane
    ("c_gs_house_shop", 17, 10, 0, 10), ("c_gs_well", 23, 11, 0, 10),          # the street
    ("c_gs_cottage", 23, 19, 1, 8),                                            # the east bank, its door west on the street
    ("c_gs_stall", 4, 9, 0, 12), ("c_gs_stall_cloth", 9, 9, 0, 12),            # the market terrace
    ("c_gs_brazier", 11, 17, 0, 6), ("c_gs_sacks", 6, 14, 0, 6),               # the green
    ("c_gs_table", 8, 21, 0, 6),
    ("c_gs_stall_cloth", 16, 18, 1, None), ("c_gs_crates", 16, 15, 0, None),   # inside the loop ("c_gs_washing", 23, 25, 0, 4),           # the lane gardens
]


FR.SIZES["fields_shop_2"] = (26, 26)


@FR.plan("fields_shop_2", "shop", "The Tithe Barn Market")
def tithe_town(H, name, s):
    """Harvest Hill (owner 2026-12-31 remake, from Pinterest: contour-terraced wheat hills with windmills, a stone farmstead
    round its yard, a market ring at a village's foot). The wheat hill rises in curved terraces to the post mill on its crown;
    the road comes up from the harvest market on the round green at the south, climbs east round the hill's flank and runs
    north through the tithe farm's yard, the great barn on one side, the dovecote and the drying shed on the other. The grange
    shop stands on the green, the reeve's house on the hill's first terrace. Tiers: the green (6), the terraces (8, 10, 12),
    the yard (12), the mill crown (14)."""
    hc = (8, 10)
    for x, z in FR.all_cells(name):
        r = ((x - hc[0]) ** 2 + (z - hc[1]) ** 2) ** 0.5 + 0.5 * FR.nz(name, "e", x, z)
        lv = 14 if r < 4.5 else 12 if r < 7.5 else 10 if r < 10.5 else 8 if r < 13.5 else 6
        if lv == 6 and z < 15:
            lv = 8                                                     # the hill's back corners stay a terrace
        if x >= 15 and z <= 12:
            lv = 12                                                    # the tithe farm's yard
        if z >= 19 and 8 <= x <= 19:
            lv = 6                                                     # the round green
        H.h[(x, z)] = lv
    FR.path(H, [(13, 25), (13, 19), (19, 17), (19, 12), (13, 9), (13, 0)], [6, 6, 8, 11, 12, 12])
    H.fixed.append(("c_vb_postmill", 8, 10, 14 - 2, 0))               # the post mill on the crown
    SR.block_rect(H, 5, 7, 11, 13)
    H.fixed.append(("c_vb_barn", 21, 5, 12 - 2, 3))                   # the great barn, doors west on the yard
    SR.block_rect(H, 18, 1, 24, 9)
    for model, (x, z), (x0, z0, x1, z1) in (("c_vb_greatapple", (16, 15), (14, 13, 18, 16)),):  # the great apple over the road's bend
        lv = H.h[(x, z)]
        for c in box(x0, z0, x1, z1):
            if c not in H.way and c not in H.verge:
                H.h[c] = lv
                H.block.append(c)
        FR.fixed(H, model, x, z, 0)
    for x in range(15, 18):                                            # the yard's beaten earth before the barn doors
        for z in range(0, 12):
            if FR.free(H, (x, z)):
                H.skin[(x, z)] = Blocks.DRY
    for x in range(9, 19):                                             # the green's trodden middle
        for z in range(20, 26):
            if FR.free(H, (x, z)) and (x - 13.5) ** 2 + (z - 22.5) ** 2 < 14:
                H.skin[(x, z)] = Blocks.DRY
    SR.stair(H, (6, 24), (6, 20), (2, 17), (2, 12))                    # the farm steps up the terraces' west end
    SR.stair(H, (7, 18), (7, 14))                                      # the miller's steps to the crown
    for model, x, z, yaw, lv in GS_TITHE:
        gs(H, model, x, z, yaw, lv, slack=0.3 if model in ("c_gs_stall", "c_gs_stall_cloth", "c_gs_well") else 0.45)
    for px in (11, 15):
        H.block.append((px, 24))
    H.fixed.append(("c_gs_bunting", 13, 24, 6, 0))
    s.interact.append(("trader", (11, 21)))
    s.interact.append(("recruiter", (16, 22)))
    land = {c for c in H.h if FR.free(H, c)}
    for c in sorted(land):                                             # the terraces sown to the edge, ripe
        if H.h[c] in (8, 10, 12) and not (c[0] >= 15 and c[1] <= 12) and FR.free(H, c):
            if not any(H.h.get((c[0] + dx, c[1] + dz), H.h[c]) <= H.h[c] - 2 for dx, dz in FR.NB):
                FR.fixed(H, "c_gs_wheat", *c, 0)
    orchard(H, name, {c for c in land if H.h[c] == 6 and (c[0] <= 7 or c[0] >= 20) and FR.free(H, c)})
    H.arena = (16, 6)


GS_TITHE = [
    ("c_gs_cart", 16, 4, 1, 12), ("c_gs_sacks", 16, 8, 0, 12), ("c_gs_bales", 23, 11, 0, 12),       # the tithe come in
    ("c_gs_logs", 21, 13, 0, 12),
    ("c_gs_house_shop", 22, 21, 1, 6), ("c_gs_well", 11, 20, 0, 6),                                    # the green
    ("c_gs_stall", 10, 23, 0, 6), ("c_gs_stall_cloth", 16, 21, 0, 6), ("c_gs_sheaves", 17, 24, 0, 6),
    ("c_gs_cottage", 2, 22, 3, None),
]


BUILDERS["fields_shop_1"] = FR.make
BUILDERS["fields_shop_2"] = FR.make


FR.SIZES["fields_junction_1"] = (26, 26)


@FR.plan("fields_junction_1", "junction", "The Market Cross")
def cross_town(H, name, s):
    """Market day at the cross (owner 2026-12-31 remake, from Pinterest: stalls ringing a stone cross on a town square, a
    street front of houses facing a market court, a village raising a new house). Built as the Fair Field is, in broad
    terraces each with its own business: the paved square in the middle with the arcaded cross, two pavilions and the
    players' stage; the street front of the shop and a cottage on the west terrace looking down on it; a new house going up
    in its timber frame on the east bank, the hoist beside it; the church yard over the north-east, gardens on the north-west.
    The road comes up from the south lane, swings east under the building site, crosses the square past the cross and climbs
    north-west through the gardens. Tiers: the south lane (5), the east bank (7), the square (9), the west terrace and the
    gardens (11), the church yard (13)."""
    for x, z in FR.all_cells(name):
        xb, zb = x + 1.5 * FR.nz(name, "xb", x, z), z + 1.5 * FR.nz(name, "zb", x, z)
        if zb >= 21.5:
            lv = 5                                                     # the south lane
        elif xb <= 5.5 and zb >= 3.5:
            lv = 11                                                    # the west terrace, the street front
        elif xb >= 18.5 and zb >= 7.5:
            lv = 7                                                     # the east bank, the building site
        elif zb <= 7.5 and xb >= 13.5:
            lv = 13                                                    # the church yard
        elif zb <= 7.5:
            lv = 11                                                    # the gardens
        else:
            lv = 9                                                     # the square
        H.h[(x, z)] = lv
    H.h = FR.merge(H.h, set())
    FR.path(H, [(13, 25), (13, 22), (20, 22), (20, 16), (15, 14), (10, 10), (10, 4), (13, 2), (13, 0)], [5, 5, 6, 7, 9, 9, 11, 12, 12])
    for c in box(6, 9, 18, 20):                                        # the square levelled and paved
        if c not in H.way and c not in H.verge:
            H.h[c], H.skin[c] = 9, Blocks.STONE
    for c in box(0, 4, 5, 21):
        if c not in H.way and c not in H.verge:
            H.h[c] = 11
    for c in box(14, 0, 25, 7):
        if c not in H.way and c not in H.verge:
            H.h[c] = 13
    for c in H.way:
        if 9 <= c[1] <= 20:
            H.skin[c] = Blocks.STONE
    for model, x, z in (("c_gs_buttercross", 9, 15), ("c_vb_pavred", 16, 10)):   # owner 2027-01-01: the cross leads, fewer set pieces
        FR.fixed(H, model, x, z, 0)
        SR.block_rect(H, x - 1, z - 1, x + 1, z + 1)
    SR.block_rect(H, 7, 13, 11, 17)                                    # the butter cross stands four tiles square
    FR.fixed(H, "c_vb_stage", 15, 18, 0)                               # the players' stage at the square's foot
    SR.block_rect(H, 13, 17, 17, 19)
    SR.stair(H, (6, 20), (3, 20))                                      # up to the street front
    SR.stair(H, (17, 9), (17, 5))                                      # up to the church yard
    for model, x, z, yaw, lv in GS_CROSS:
        gs(H, model, x, z, yaw, lv, slack=0.3 if model in ("c_gs_stall", "c_gs_stall_cloth", "c_gs_well") else 0.45)
    for px in (11, 15):
        H.block.append((px, 23))
    H.fixed.append(("c_gs_bunting", 13, 23, H.h[(13, 23)], 0))
    land = {c for c in H.h if FR.free(H, c)}
    orchard(H, name, {c for c in land if H.h[c] == 11 and c[1] <= 7 and c[0] >= 1})
    FR.crops(H, name, {c for c in land if H.h[c] == 5 and (c[0] <= 9 or c[0] >= 17)})
    for x, z, yaw in ((21, 9, 0), (24, 12, 1), (21, 15, 2)):          # the east bank orchard: three old apples, not a filler grid
        if FR.free(H, (x, z)):
            FR.fixed(H, "c_gs_appletree", x, z, yaw)
            H.block.append((x, z))
    FR.grove(H, name, {c for c in land if c[0] >= 19 and 7 <= c[1] <= 17 and FR.free(H, c)}, 2, ("c_flowers_a", "c_flowers_b"), "om")   # wildflowers under the crowns
    H.tidy = True
    beds(H, name, ("c_flowers_a", "c_flowers_b"), ("c_wf_ferns", "c_fern"))
    H.arena = (12, 14)


GS_CROSS = [
    ("c_gs_house_shop", 3, 16, 3, 11), ("c_gs_cottage", 3, 9, 3, 11),                              # the street front
    ("c_gs_church", 22, 3, 0, 13), ("c_gs_graves", 17, 3, 0, 13), ("c_gs_lantern", 15, 6, 0, 13),
    ("c_gs_stall", 12, 9, 0, 9), ("c_gs_stall_cloth", 9, 19, 0, 9), ("c_gs_well", 18, 13, 0, 9),     # the square
    ("c_gs_cart", 22, 19, 1, 7),                                         # the building site
    ("c_gs_arbour", 6, 3, 0, 11), ("c_gs_shrine", 3, 1, 0, None),                                     # the gardens
]


FR.SIZES["fields_junction_2"] = (26, 26)


@FR.plan("fields_junction_2", "junction", "The Coaching Inn")
def inn_town(H, name, s):
    """The Coaching Inn as a hill town, at game scale on a village-size map (owner 2026-12-31: two houses, the shop counted,
    red roofs). Where the roads meet, the great timbered inn fills the east on its yard terrace, carts and the well before it;
    the road climbs from the south past the shop and the cottage in a dog-leg and up the hill street between the inn and the
    stable barn on the west terrace; gardens round the edges. Tiers: the south lane (3-5), the inn yard (6), the north bank (9),
    the barn terrace (10)."""
    for x, z in FR.all_cells(name):
        if x >= 15 and 4 <= z <= 19:
            lv = 6                                                     # the inn yard
        elif x >= 15 and z >= 20:
            lv = 4
        elif x >= 15:
            lv = 9
        elif x <= 12 and z <= 12:
            lv = 10                                                    # the barn terrace
        elif x <= 5 and z >= 15:
            lv = 5
        else:
            lv = 6
        H.h[(x, z)] = lv
    FR.path(H, [(13, 25), (13, 21), (7, 21), (7, 15), (13, 15), (13, 0)], [3, 3, 5, 7, 7, 11])
    for c in H.h:
        if 15 <= c[0] <= 25 and 4 <= c[1] <= 19 and FR.free(H, c):
            H.h[c], H.skin[c] = 6, Blocks.DRY
    FR.fixed(H, "c_vb_inn", 20, 11, 3)
    SR.block_rect(H, 17, 6, 24, 15)
    H.fixed.append(("c_vb_barn", 5, 6, 10 - 2, 1))
    SR.block_rect(H, 2, 3, 8, 9)
    for model, x, z, yaw, lv in GS_INN:
        gs(H, model, x, z, yaw, lv, slack=0.3 if model in ("c_gs_stall", "c_gs_stall_cloth", "c_gs_well") else 0.45)
    for px in (11, 15):
        H.block.append((px, 4))
    H.fixed.append(("c_gs_bunting", 13, 4, H.h[(13, 4)], 0))
    land = {c for c in H.h if FR.free(H, c)}
    orchard(H, name, {c for c in land if H.h[c] == 9})
    FR.grove(H, name, {c for c in land if H.h[c] == 10 and M.hsh(name, "tg", *c) % 2 == 0}, 3, ("c_tree_broad", "c_tree_young"), "tw")
    FR.crops(H, name, {c for c in land if H.h[c] in (4, 5)})
    SR.tufts(H, name, {c for c in H.h if FR.free(H, c)}, 3, "garden", ("c_flowers_a", "c_flowers_b", "c_fern", "c_wf_ferns"))
    H.arena = (10, 17)


GS_INN = [
    ("c_gs_house_shop", 18, 23, 1, 4), ("c_gs_cottage", 3, 18, 3, 5),         # the shop and the cottage, doors to the lane
    ("c_gs_cart", 17, 18, 0, 6), ("c_gs_well", 22, 18, 0, 6), ("c_gs_casks", 16, 4, 0, 6),   # the inn yard
    ("c_gs_cart", 10, 5, 0, 10), ("c_gs_bales", 9, 11, 0, 10),               # the barn terrace
    ("c_gs_logs", 10, 18, 0, None), ("c_gs_washing", 9, 24, 0, None),
]


BUILDERS["fields_junction_1"] = FR.make
BUILDERS["fields_junction_2"] = FR.make


# ------------------------------------------------------------------ the campfires at game scale (owner 2027-01-01: "looks bad compared to my other scenes")
from kinds_common import gs_all, piece, zones   # noqa: E402
from river_kinds import water   # noqa: E402


FR.SIZES["fields_campfire_1"] = (26, 26)


@FR.plan("fields_campfire_1", "campfire", "The Threshing Barn")
def barn_camp(H, name, s):
    """Harvest home at the great barn. Travellers sleep in the threshing barn on its raised yard, the big doors open on the fire;
    below it the rickyard's ricks stand in a row with the last sheaves, and a wagon waits to be unloaded; the farm's old orchard
    rises behind on the north bank, tents pitched under its apple trees; a duck pond lies in the south-west corner by the lane.
    The road climbs from the south lane through the rickyard, past the barn door and out north through the orchard.
    Tiers: the pond (3), the south lane (4), the rickyard (6), the barn yard (8), the orchard bank (10)."""
    def rule(x, z):
        if z >= 22.5:
            return 4
        if z <= 3.5 or (x >= 19.5 and z <= 11.5):
            return 10
        if x <= 11.5 and z <= 14.5:
            return 8
        return 6
    zones(H, name, rule, 1.2)
    FR.path(H, [(13, 25), (13, 21), (15, 19), (15, 14), (13, 11), (13, 0)], [4, 4, 6, 6, 8, 10])
    water(H, name, set(box(1, 22, 7, 25)) - set(box(1, 22, 2, 22)), lilies=5)
    piece(H, "c_lv_drybarn", 6, 8, 0)
    SR.block_rect(H, 3, 4, 9, 12)
    gs_all(H, [
        ("c_gs_spit", 6, 14, 0, 8), ("c_gs_bench", 3, 16, 0, 8), ("c_gs_bench", 9, 16, 0, 8),        # the fire before the barn doors
        ("c_gs_sheaves", 11, 14, 0, 8), ("c_gs_bales", 2, 13, 1, 8),
        ("c_gs_rick", 18, 15, 0, 6), ("c_gs_rick", 21, 15, 0, 6), ("c_gs_rick", 24, 15, 0, 6),       # the rickyard
        ("c_gs_cart", 20, 19, 0, 6), ("c_gs_sheaves", 24, 19, 0, 6), ("c_gs_sacks", 9, 20, 0, 6),
        ("c_gs_tent", 17, 7, 3, None), ("c_gs_tent", 23, 7, 3, None),                                   # tents under the orchard
        ("c_gs_well", 10, 24, 0, 4),
    ])
    SR.stair(H, (8, 18), (8, 16))                                      # the rickyard up onto the barn yard
    s.interact.append(("shrine", (9, 14)))
    land = {c for c in H.h if FR.free(H, c)}
    orchard(H, name, {c for c in land if H.h[c] == 10 and 1 <= c[0] <= 24 and c[1] >= 1}, step=4)
    FR.crops(H, name, {c for c in land if H.h[c] == 4 and c[0] >= 16})
    H.tidy = True
    beds(H, name)
    H.arena = (12, 17)


FR.SIZES["fields_campfire_2"] = (26, 26)


@FR.plan("fields_campfire_2", "campfire", "The Rickyard")
def rick_camp(H, name, s):
    """The drovers' camp at the upland rickyard. The post mill turns on its knoll to the north-east, over everything; below it the
    ricks stand round the yard on their staddles, and the drovers' fire burns in the middle with the harvest table beside it;
    wheat terraces step down the west side and the south lane runs past the stubble. The road comes up from the lane, skirts the
    yard and climbs north past the foot of the knoll. Tiers: the lane (4), the yard and stubble (6), the west terrace (8),
    the north bank (8), the mill knoll (11)."""
    def rule(x, z):
        if (x - 19.5) ** 2 + (z - 6) ** 2 < 32:
            return 11
        if z >= 21.5:
            return 4
        if z <= 2.5:
            return 8
        if x <= 3.5:
            return 8
        return 6
    zones(H, name, rule, 1.0)
    FR.path(H, [(13, 25), (13, 22), (16, 19), (16, 14), (13, 11), (13, 0)], [4, 4, 6, 6, 6, 8])
    piece(H, "c_vb_postmill", 20, 6, 0)
    SR.block_rect(H, 17, 3, 23, 9)
    gs_all(H, [
        ("c_gs_rick", 6, 9, 0, 6), ("c_gs_rick", 10, 9, 0, 6), ("c_gs_rick", 6, 20, 0, 6),           # the ricks round the yard
        ("c_gs_rick", 10, 20, 0, 6), ("c_gs_rick", 22, 18, 1, 6),
        ("c_gs_spit", 8, 14, 0, 6), ("c_gs_table", 11, 15, 0, 6), ("c_gs_bench", 8, 17, 0, 6),       # the drovers' fire
        ("c_gs_tent", 20, 14, 3, 6), ("c_gs_cart", 23, 22, 0, None), ("c_gs_bales", 5, 12, 1, 6), ("c_gs_sacks", 18, 11, 0, 6),
        ("c_gs_flock", 20, 23, 0, None),
    ])
    SR.stair(H, (15, 9), (17, 10))                                     # up onto the knoll
    s.interact.append(("shrine", (10, 13)))
    land = {c for c in H.h if FR.free(H, c)}
    FR.crops(H, name, {c for c in land if (H.h[c] == 8 and c[0] <= 3) or (H.h[c] == 4 and c[0] <= 10)})
    orchard(H, name, {c for c in land if H.h[c] == 8 and c[1] <= 2 and c[0] <= 12}, step=4, salt="nb")
    H.tidy = True
    beds(H, name)
    H.arena = (12, 16)


BUILDERS["fields_campfire_1"] = FR.make
BUILDERS["fields_campfire_2"] = FR.make


# ------------------------------------------------------------- the rival camps at landmark size (owner 2027-01-01: "remake the rival camps")
from kinds_common import palisade, hung, wall_ring, piece as _piece, gs_all as _gs_all, zones as _zones   # noqa: E402

FR.SIZES["fields_rival_1"] = (26, 26)


@FR.plan("fields_rival_1", "rival_camp", "The Taken Manor")
def taken_manor(H, name, s):
    """The rival has seized the manor. The great hall stands on its raised platform along the west of the walled yard; the yard
    is the rival's camp, tents and fire and racks under their banners; the road comes in from the south fields through the
    gate tower in the manor wall, crosses the yard and climbs out past the orchard on the north bank. The east garden terrace
    is walled too. Tiers: the south fields (4), the yard (6), the wall walk (9), the hall platform and east garden (8), the
    north orchard (9)."""
    def rule(x, z):
        if z >= 21.5:
            return 4
        if z <= 3.5:
            return 9
        if x <= 9.5 and z <= 17.5:
            return 8                                                      # the hall platform
        if x >= 20.5 and z <= 12.5:
            return 8                                                      # the east garden
        return 6
    _zones(H, name, rule, 0.0)
    FR.path(H, [(13, 25), (13, 22), (13, 19), (13, 4), (13, 0)], [4, 4, 6, 6, 9])
    wall_ring(H, [(x, 20) for x in range(0, 26) if not 11 <= x <= 15], 9)
    gate = H.h[(13, 20)]
    FR.fixed(H, "c_gs_gatetower", 13, 20, 0, lv=gate)
    SR.block_rect(H, 10, 19, 11, 21)
    SR.block_rect(H, 15, 19, 16, 21)
    _piece(H, "c_vb_greathall", 5, 10, 4, 0, rz=6)
    SR.stair(H, (11, 17), (9, 17))
    SR.stair(H, (18, 9), (20, 9))
    SR.stair(H, (3, 19), (3, 21))
    _gs_all(H, [
        ("c_gs_tent", 17, 15, 0, 6), ("c_gs_tent", 23, 16, 3, 6), ("c_gs_tent", 23, 5, 3, 8),           # the rival's camp in the yard
        ("c_gs_spit", 17, 11, 0, 6), ("c_gs_bench", 17, 6, 0, 6), ("c_gs_weaponrack", 20, 18, 0, 6),
        ("c_gs_fallenarms", 7, 19, 0, 6), ("c_gs_brazier", 11, 15, 0, 6), ("c_gs_brazier", 15, 18, 0, 6),
        ("c_gs_casks", 22, 11, 0, 8), ("c_gs_crates", 17, 2, 0, None), ("c_gs_cart", 7, 23, 0, 4),
        ("c_gs_sheaves", 20, 24, 0, 4), ("c_gs_chevfrise", 18, 22, 0, 4),
    ])
    hung(H, [("c_hk_banner", 11, 18, 2), ("c_hk_banner", 15, 17, 2), ("c_hk_banner", 10, 7, 1)])
    land = {c for c in H.h if FR.free(H, c)}
    FR.crops(H, name, {c for c in land if H.h[c] == 4 and (c[0] <= 10 or c[0] >= 16)})
    orchard(H, name, {c for c in land if H.h[c] == 9 and c[1] <= 3}, step=4, salt="mo")
    H.tidy = True
    beds(H, name)
    H.arena = (16, 9)


FR.SIZES["fields_rival_2"] = (26, 26)


@FR.plan("fields_rival_2", "rival_camp", "The Trebuchet Field")
def trebuchet_field(H, name, s):
    """The rival's siege park in the fields. On the knoll in the north-east the great trebuchet stands ready, its stone shot piled
    by it; two catapults and a row of mantlets hold the earth rampart along the north; the camp, tents and fire and racks,
    fills the stubble below, a line of chevaux-de-frise across the south; the wheat still stands in the west field. The road
    comes up from the south through the stakes and climbs the rampart north. Tiers: the south lane (4), the west field (5), the
    camp (6), the rampart (8), the knoll (10)."""
    def rule(x, z):
        if z >= 21.5:
            return 4
        if x >= 16.5 and z <= 11.5:
            return 10                                                     # the knoll
        if z <= 2.5:
            return 8                                                      # the rampart
        if x <= 9.5 and z >= 12.5:
            return 5                                                      # the west field
        return 6
    _zones(H, name, rule, 0.0)
    FR.path(H, [(13, 25), (13, 22), (13, 20), (13, 5), (13, 0)], [4, 4, 6, 6, 8])
    _piece(H, "c_gs_trebuchet", 21, 6, 2, 0, rz=4)
    SR.stair(H, (20, 15), (20, 11))
    SR.stair(H, (6, 5), (6, 3))
    SR.stair(H, (11, 12), (9, 12))
    _gs_all(H, [
        ("c_gs_blocks", 17, 9, 0, 10), ("c_gs_blocks", 17, 5, 0, 10), ("c_gs_catapult", 3, 5, 0, 6), ("c_gs_catapult", 9, 6, 0, 6),                                  # the trebuchet's shot
        ("c_gs_mantlet", 4, 1, 0, 8), ("c_gs_mantlet", 9, 1, 0, 8),
        ("c_gs_tent", 17, 17, 0, 6), ("c_gs_tent", 23, 17, 3, 6), ("c_gs_spit", 8, 9, 0, 6), ("c_gs_bench", 3, 9, 0, 6),
        ("c_gs_weaponrack", 17, 14, 0, 6), ("c_gs_fallenarms", 24, 14, 0, 6),
        ("c_gs_chevfrise", 4, 20, 0, 6), ("c_gs_chevfrise", 8, 20, 0, 6), ("c_gs_chevfrise", 18, 20, 0, 6), ("c_gs_chevfrise", 22, 20, 0, 6),
        ("c_gs_cart", 20, 24, 0, 4),
    ])
    hung(H, [("c_hk_banner", 16, 4, 1), ("c_hk_banner", 12, 19, 2), ("c_hk_banner", 14, 19, 2)])
    land = {c for c in H.h if FR.free(H, c)}
    FR.crops(H, name, {c for c in land if H.h[c] == 5 or (H.h[c] == 4 and c[0] <= 10)})
    H.tidy = True
    beds(H, name)
    H.arena = (14, 12)


BUILDERS["fields_rival_1"] = FR.make
BUILDERS["fields_rival_2"] = FR.make


if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(BUILDERS)):
        BUILDERS[n](n)
