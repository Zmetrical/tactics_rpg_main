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
        model = "c_fence" if c in edge and M.hsh(name, "fe", *c) % 3 else ("c_hives" if M.hsh(name, "hv", *c) % 17 == 0 else crop)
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


@FR.plan("fields_shop_1", "shop", "The Fair Field")
def fair_town(H, name, s):
    """The Fair Field as a town (owner: "shop does not need wall its a town"). Fair day in a hill town: the road climbs from the
    south lane in a switchback past the fair green, where the maypole, the coloured pavilions and the players' stage stand, up the
    street between the houses to the market hall on the top terrace, its bell turret the highest thing in the room. Tiers: the south
    lane (4), the fair green (6), the east houses (8-10), the market terrace (12), the church yard (14)."""
    for x, z in FR.ALL:
        xb, zb = x + 1.5 * FR.nz(name, "xb", x, z), z + 1.5 * FR.nz(name, "zb", x, z)
        if zb >= 18.5:
            lv = 4                                                     # the south lane and its gardens
        elif xb < 9.5 and zb >= 11.5:
            lv = 6                                                     # the fair green
        elif xb < 9.5:
            lv = 12                                                    # the market terrace
        elif zb < 4.5 and xb > 12.5:
            lv = 14                                                    # the church yard
        elif xb > 17.5 and zb >= 11.5:
            lv = 8
        else:
            lv = 10
        H.h[(x, z)] = lv
    H.h = FR.merge(H.h, set())
    FR.path(H, [(11, 20), (11, 18), (16, 18), (16, 12), (11, 12), (11, 0)], [4, 4, 6, 9, 10, 13])
    for x in range(1, 10):                                             # the green and the market terrace levelled
        for z in range(12, 19):
            if (x, z) not in H.way and (x, z) not in H.verge:
                H.h[(x, z)] = 6
        for z in range(1, 11):
            if (x, z) not in H.way and (x, z) not in H.verge:
                H.h[(x, z)] = 12
    FR.fixed(H, "c_vb_market", 5, 5, 0)                                # the market hall, 9 x 7
    SR.block_rect(H, 1, 2, 9, 8)
    for model, x, z in (("c_vb_maypole", 5, 15), ("c_vb_pavred", 2, 13), ("c_vb_pavblue", 8, 13), ("c_vb_pavgold", 2, 17)):
        FR.fixed(H, model, x, z, 0)
        SR.block_rect(H, x - 1, z - 1, x + 1, z + 1)
    for c in H.h:
        if 1 <= c[0] <= 9 and 12 <= c[1] <= 18 and 5 <= (c[0] - 5) ** 2 + (c[1] - 15) ** 2 <= 9 and c not in H.block:
            H.skin[c] = Blocks.DRY                                     # the dancers' ring
    for model, x, z, yaw in (("c_house_shop", 14, 7, 0), ("c_house_low", 18, 7, 0), ("c_house_cot", 21, 8, 3), ("c_church", 16, 2, 0),
                             ("c_house_tall", 20, 2, 0), ("c_house_cot", 20, 15, 3), ("c_house_shop", 19, 19, 2), ("c_house_cot", 3, 19, 2)):
        _town_house(H, model, x, z, yaw)
    SR.stair(H, (10, 17), (8, 17))                                     # the lane up onto the green
    SR.stair(H, (10, 10), (8, 10))
    for x, z, yaw in ((4, 12, 0), (7, 17, 0), (14, 17, 0), (13, 11, 1)):
        H.fixed.append(("c_vb_bunting", x, z, H.h[(x, z)], yaw))
    _wares(H, name, [("c_stall_bread", 3, 10, 0), ("c_stall_cloth", 6, 10, 0), ("c_stall_bread", 8, 9, 0), ("c_f_crates", 1, 10, 0),
                     ("c_stall_cloth", 13, 14, 3), ("c_stall_bread", 13, 16, 3), ("c_cart", 14, 9, 1), ("c_well", 18, 11, 0), ("c_f_casks", 7, 18, 0),
                     ("c_f_table", 4, 16, 1), ("c_f_table", 6, 17, 0), ("c_brazier", 9, 14, 0), ("c_f_sacks", 15, 15, 0), ("c_washing", 22, 12, 0),
                     ("c_hives", 1, 19, 0), ("c_woodstack", 22, 5, 0), ("c_f_rack", 13, 4, 0), ("c_f_crates", 17, 10, 0)])
    s.interact.append(("trader", (5, 10)))
    s.interact.append(("recruiter", (13, 15)))
    land = {c for c in H.h if FR.free(H, c)}
    FR.grove(H, name, {c for c in land if c[0] >= 13 and H.h[c] >= 8 and M.hsh(name, "tg", *c) % 3 == 0}, 3,
             ("c_tree_broad", "c_tree_young", "cliff_pine", "c_vb_fruittree"), "tw")
    FR.crops(H, name, {c for c in land if H.h[c] == 4 and (c[0] <= 7 or c[0] >= 15)})
    SR.tufts(H, name, {c for c in H.h if FR.free(H, c)}, 3, "garden", ("c_flowers_a", "c_flowers_b", "c_fern", "c_wf_ferns"))
    H.arena = (5, 14)


@FR.plan("fields_shop_2", "shop", "The Tithe Barn Market")
def tithe_town(H, name, s):
    """The Tithe Barn Market as a town. Rent day below the abbey's great barn: the road climbs from the south square where the stalls
    stand thick round the well, east up the street between the houses, and back west along the terrace to the barn, whose wide
    doors open on the upper market; the abbey grange's houses step up the east; the orchard on the north-west bank. Tiers: the stall
    square (5), the street houses (8-11), the barn terrace (12), the orchard bank (15)."""
    for x, z in FR.ALL:
        xb, zb = x + 1.5 * FR.nz(name, "xb", x, z), z + 1.5 * FR.nz(name, "zb", x, z)
        if zb >= 12.5 and xb < 10.5:
            lv = 5                                                     # the stall square
        elif zb >= 15.5:
            lv = 6
        elif xb < 10.5:
            lv = 15 if xb < 2.5 or zb < 1.5 else 12                    # the barn terrace, the orchard bank behind
        elif xb > 18.5:
            lv = 11
        else:
            lv = 8
        H.h[(x, z)] = lv
    H.h = FR.merge(H.h, set())
    FR.path(H, [(11, 20), (11, 17), (16, 17), (16, 10), (11, 10), (11, 0)], [5, 5, 7, 10, 11, 13])
    for x in range(1, 10):
        for z in range(13, 20):
            if FR.free(H, (x, z)):
                H.h[(x, z)] = 5
        for z in range(3, 11):
            if FR.free(H, (x, z)):
                H.h[(x, z)] = 12
    H.fixed.append(("c_vb_barn", 6, 6, 12 - 2, 1))                    # the tithe barn, doors to the road
    SR.block_rect(H, 3, 3, 9, 9)
    for c in H.h:
        if 1 <= c[0] <= 9 and 13 <= c[1] <= 19 and c not in H.block:
            H.skin[c] = Blocks.STONE                                   # the paved square
    for model, x, z, yaw in (("c_house_shop", 14, 14, 3), ("c_house_low", 20, 14, 3), ("c_house_tall", 14, 6, 0), ("c_house_cot", 19, 7, 3),
                             ("c_house_shop", 20, 2, 0), ("c_house_cot", 15, 2, 0), ("c_house_low", 20, 19, 2)):
        _town_house(H, model, x, z, yaw)
    for x, z, yaw in ((5, 12, 0), (9, 16, 1), (13, 11, 1)):
        H.fixed.append(("c_vb_bunting", x, z, H.h[(x, z)], yaw))
    _wares(H, name, [("c_stall_bread", 2, 14, 1), ("c_stall_cloth", 2, 17, 1), ("c_stall_bread", 5, 19, 2), ("c_stall_cloth", 8, 18, 3),
                     ("c_well", 5, 16, 0), ("c_f_crates", 7, 14, 0), ("c_f_casks", 3, 19, 0), ("c_cart", 8, 13, 0), ("c_f_sacks", 1, 15, 0),
                     ("c_stall_cloth", 2, 10, 0), ("c_stall_bread", 9, 10, 1), ("c_f_sacks", 7, 10, 0), ("c_lv_sheaf", 10, 4, 0),
                     ("c_cart", 13, 9, 1), ("c_f_rack", 17, 12, 0), ("c_washing", 22, 10, 0), ("c_woodstack", 17, 4, 0), ("c_hives", 22, 17, 0)])
    s.interact.append(("trader", (6, 15)))
    s.interact.append(("recruiter", (13, 12)))
    land = {c for c in H.h if FR.free(H, c)}
    FR.grove(H, name, {c for c in land if H.h[c] >= 15}, 2, ("c_vb_fruittree", "c_vb_fruittree", "c_tree_young"), "orch")
    FR.grove(H, name, {c for c in land if c[0] >= 12 and H.h[c] in (8, 11) and M.hsh(name, "tg", *c) % 3 == 0}, 3,
             ("c_tree_broad", "c_tree_young", "cliff_pine"), "tw")
    FR.crops(H, name, {c for c in land if H.h[c] == 6 and c[0] >= 13})
    SR.tufts(H, name, {c for c in H.h if FR.free(H, c)}, 3, "garden", ("c_flowers_a", "c_flowers_b", "c_fern", "c_wf_ferns"))
    H.arena = (5, 17)


BUILDERS["fields_shop_1"] = FR.make
BUILDERS["fields_shop_2"] = FR.make


@FR.plan("fields_junction_1", "junction", "The Market Cross")
def cross_town(H, name, s):
    """The Market Cross as a hill town (owner 2026-12-31: like the village scenes). The road climbs from the south lane in a dog-leg to
    the square, where the arcaded market cross stands among the stalls, and leaves north up the hill street; the church and the
    houses stand round the square on their terraces, gardens in the low corners. Tiers: the south lane (4-6), the square (8), the
    east terrace (10), the west terrace and the hill street (11)."""
    for x, z in FR.ALL:
        if x <= 5 and z >= 14:
            lv = 5
        elif z >= 17:
            lv = 4
        elif x <= 7 and z <= 12:
            lv = 11
        elif 8 <= x <= 16 and 7 <= z <= 13:
            lv = 8                                                     # the square
        elif x >= 17 and z <= 11:
            lv = 10
        elif x >= 17:
            lv = 7
        elif z <= 6:
            lv = 11
        else:
            lv = 6
        H.h[(x, z)] = lv
    FR.path(H, [(11, 20), (11, 18), (7, 18), (7, 14), (11, 14), (11, 7), (11, 0)], [4, 4, 6, 8, 8, 8, 12])
    for c in H.h:
        if 8 <= c[0] <= 16 and 7 <= c[1] <= 13 and c not in H.way:
            H.h[c], H.skin[c] = 8, Blocks.STONE
    for c in H.way:
        H.skin[c] = Blocks.STONE if 7 <= c[1] <= 14 else Blocks.ROAD
    FR.fixed(H, "c_mc_cross", 14, 10, 0)
    SR.block_rect(H, 13, 9, 15, 11)
    for model, x, z, yaw in (("c_church", 3, 3, 0), ("c_house_tall", 3, 9, 1), ("c_house_shop", 6, 6, 1), ("c_house_cot", 14, 3, 0),
                             ("c_house_shop", 19, 3, 0), ("c_house_low", 19, 8, 3), ("c_house_cot", 21, 14, 3), ("c_house_shop", 15, 19, 2),
                             ("c_house_cot", 20, 19, 2), ("c_house_low", 2, 17, 1)):
        _town_house(H, model, x, z, yaw)
    SR.stair(H, (8, 11), (5, 11))
    SR.stair(H, (16, 7), (16, 5), (17, 5))
    for x, z, yaw in ((9, 8, 1), (13, 13, 0), (16, 12, 1)):
        H.fixed.append(("c_vb_bunting", x, z, H.h[(x, z)], yaw))
    _wares(H, name, [("c_stall_bread", 9, 12, 0), ("c_stall_cloth", 13, 7, 2), ("c_stall_bread", 16, 9, 3), ("c_stall_cloth", 16, 13, 3),
                     ("c_well", 9, 9, 0), ("c_f_crates", 12, 12, 0), ("c_f_casks", 15, 13, 0), ("c_cart", 13, 15, 1), ("c_f_sacks", 8, 13, 0),
                     ("c_washing", 22, 6, 0), ("c_hives", 1, 20, 0), ("c_woodstack", 5, 1, 0), ("c_brazier", 12, 8, 0), ("c_f_table", 15, 16, 0)])
    land = {c for c in H.h if FR.free(H, c)}
    FR.grove(H, name, {c for c in land if H.h[c] >= 10 and M.hsh(name, "tg", *c) % 2 == 0}, 3,
             ("c_tree_broad", "c_tree_young", "cliff_pine", "c_vb_fruittree"), "tw")
    FR.crops(H, name, {c for c in land if H.h[c] in (4, 7) and c[0] >= 13})
    SR.tufts(H, name, {c for c in H.h if FR.free(H, c)}, 3, "garden", ("c_flowers_a", "c_flowers_b", "c_fern", "c_wf_ferns"))
    H.arena = (10, 10)


@FR.plan("fields_junction_2", "junction", "The Coaching Inn")
def inn_town(H, name, s):
    """The Coaching Inn as a hill town. Where the roads meet, the great timbered inn fills the east on its yard terrace; the road
    climbs from the south past the cottages in a dog-leg and up the hill street between the inn and the stable barn on the west
    terrace; gardens and orchard round the edges. Tiers: the south lane (3-5), the inn yard (6), the barn terrace (10), the north
    bank (9)."""
    for x, z in FR.ALL:
        if x >= 13 and 3 <= z <= 15:
            lv = 6                                                     # the inn yard
        elif x >= 13 and z >= 16:
            lv = 4
        elif x >= 13:
            lv = 9
        elif x <= 9 and z <= 10:
            lv = 10                                                    # the barn terrace
        elif x <= 4 and z >= 12:
            lv = 5
        else:
            lv = 6
        H.h[(x, z)] = lv
    FR.path(H, [(11, 20), (11, 17), (6, 17), (6, 12), (11, 12), (11, 0)], [3, 3, 5, 7, 7, 11])
    for c in H.h:
        if 13 <= c[0] <= 22 and 3 <= c[1] <= 15 and FR.free(H, c):
            H.h[c], H.skin[c] = 6, Blocks.DRY
    FR.fixed(H, "c_vb_inn", 17, 9, 3)
    SR.block_rect(H, 14, 4, 21, 13)
    H.fixed.append(("c_vb_barn", 4, 5, 10 - 2, 1))
    SR.block_rect(H, 1, 2, 7, 8)
    for model, x, z, yaw in (("c_house_cot", 3, 14, 1), ("c_house_low", 2, 19, 2), ("c_house_shop", 15, 18, 2), ("c_house_cot", 20, 18, 2)):
        _town_house(H, model, x, z, yaw)
    for x, z, yaw in ((12, 14, 0), (13, 4, 1)):
        H.fixed.append(("c_vb_bunting", x, z, H.h[(x, z)], yaw))
    _wares(H, name, [("c_cart", 14, 15, 1), ("c_cart", 20, 15, 0), ("c_vb_stack", 22, 14, 0), ("c_f_casks", 13, 13, 0), ("c_sign_tavern", 13, 9, 1),
                     ("c_f_crates", 22, 3, 0), ("c_well", 18, 15, 0), ("c_vb_stack", 8, 9, 0), ("c_lv_sheaf", 9, 3, 0), ("c_cart", 9, 6, 0),
                     ("c_washing", 1, 11, 0), ("c_hives", 4, 16, 0), ("c_woodstack", 8, 14, 0), ("c_f_sacks", 9, 16, 0)])
    land = {c for c in H.h if FR.free(H, c)}
    FR.grove(H, name, {c for c in land if H.h[c] == 9}, 2, ("c_vb_fruittree", "c_tree_young", "c_tree_broad"), "orch")
    FR.grove(H, name, {c for c in land if H.h[c] == 10 and M.hsh(name, "tg", *c) % 2 == 0}, 3, ("c_tree_broad", "cliff_pine"), "tw")
    FR.crops(H, name, {c for c in land if H.h[c] in (4, 5)})
    SR.tufts(H, name, {c for c in H.h if FR.free(H, c)}, 3, "garden", ("c_flowers_a", "c_flowers_b", "c_fern", "c_wf_ferns"))
    H.arena = (9, 14)


BUILDERS["fields_junction_1"] = FR.make
BUILDERS["fields_junction_2"] = FR.make


if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(BUILDERS)):
        BUILDERS[n](n)
