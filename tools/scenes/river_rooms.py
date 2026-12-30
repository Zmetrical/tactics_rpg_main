"""River Valley fight rooms remade as landmarks (owner, 2026-12-30: ideas with reference boards; first layouts redone the same day as room-filling
dioramas: "A great bridge", "A castle to the walls", "A shipyard to the walls"): river_1 The Bridge Tower (battle_2), river_2 The Water Castle (elite_2), river_3 The Shipwright's
Slip (miniboss_2). Built to the landmark rule (docs/exploration/set_dressing_rules.md section 8). Slots in
tools/scenes/showcase_slots.json. Run: python tools/scenes/river_rooms.py [name ...]
"""
import math
import sys

from field_rooms import WX, D, S, M, MS, Blocks, _raise, _ladder, fit_faces

WET = 1                                                                               # the river's bed; the water model hangs on it


FACES = (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1))


def _masonry(s, b, cells, name, top=34, caps=()):
    """Stonework as on the approved rooms (hill_2): coursed stone and arrow slits on every bare face of `cells`, broken mossy caps on
    the `caps` tops, moss streaks down the tall faces."""
    h = s.h
    fit_faces(s, b, cells, lambda x, z, lo, k: ("c_tg_slit%d" if k >= 5 and M.hsh(name, "sl", x, z) % 4 == 0 else "c_tg_face%d") % k, top=top)
    for c in sorted(caps):
        MS._at(s, "c_ab_cap%d" % (M.hsh(name, "cap", *c) % 4), c[0], c[1], h[c], M.hsh(name, "cy", *c) % 4)
    for c in sorted(cells):
        for (dx, dz), yaw in FACES:
            if h.get((c[0] + dx, c[1] + dz), 99) < h[c] - 5 and M.hsh(name, "wm", c[0], c[1], yaw) % 3 == 0:
                MS._at(s, "c_wf_wallmoss", c[0], c[1], h[c], yaw)


def _clutter(s, h, cells, name, models, share, solid=False, keep_off=()):
    """The room's story strewn over its floors (as the quarry's blocks, the hall's ash): one of `models` on about 1 in `share` free cells."""
    for c in sorted(cells):
        if c in s.taken or c in s.reserved or c in s.road or c in keep_off or M.hsh(name, "cl", *c) % share:
            continue
        MS._at(s, models[M.hsh(name, "cm", *c) % len(models)], c[0], c[1], h[c], M.hsh(name, "cy2", *c) % 4)
        if solid:
            MS.solid(s, [c])


def _planking(s, b, cells, windows=(), top=34, decks=()):
    """A ship's planked sides on every bare face of `cells`, stern-gallery windows in the top run of the `windows` cells; deck planks
    on the tops of `cells` and on the (cell, level) `decks`."""
    fit_faces(s, b, cells, lambda x, z, lo, k: ("c_rw_hullwin%d" if (x, z) in windows and k >= 4 and lo >= 10 else "c_rw_hull%d") % k, top=top)


def _rock(s, h, cells, name):
    """A boulder on a few rock tops; the faces stay plain (owner: NDS-style)."""
    for c in sorted(cells):
        if M.hsh(name, "bd", *c) % 11 == 0 and c not in s.taken:
            MS._at(s, ("c_boulder_a", "c_boulder_b", "c_crag_a")[M.hsh(name, "bk", *c) % 3], c[0], c[1], h[c], M.hsh(name, "by", *c) % 4)


def _shore(s, h, water, name, share=3):
    """Reeds on the land along the water."""
    for c in sorted(h):
        if c in water or c in s.taken or c in s.reserved:
            continue
        if any((c[0] + dx, c[1] + dz) in water for (dx, dz), _y in FACES) and M.hsh(name, "rd", *c) % share == 0:
            MS._at(s, "reeds", c[0], c[1], h[c], M.hsh(name, "ry", *c) % 4)


def _plant(s, h, cells, name, trees=("cliff_pine", "cliff_pine", "c_tree_young", "cypress"), every=6, keep_off=()):
    """Trees in loose stands, ferns and flowers between, on the grass `cells` (owner 2026-12-30: "too empty" beside the other rooms)."""
    for c in sorted(cells):
        if c in s.taken or c in s.reserved or c in s.road or c in keep_off:
            continue
        r = M.hsh(name, "green", *c) % 100                                                               # as the quarry: pines on a quarter, flowers on a fifth
        if r < 100 // every * 1.0 + 4:
            MS._at(s, trees[M.hsh(name, "tk", *c) % len(trees)], c[0], c[1], h[c], M.hsh(name, "ty", *c) % 4)
            MS.solid(s, [c])
        elif r < 100 // every + 26:
            MS._at(s, ("c_fern", "c_flowers_a", "c_flowers_b", "c_wf_ferns")[M.hsh(name, "fk", *c) % 4], c[0], c[1], h[c], M.hsh(name, "fy", *c) % 4)


def _merlons(s, h, cells, outside, name):
    """Merlons on the outer edge of wall-walk `cells`: every side whose neighbour is in `outside`."""
    for c in sorted(cells):
        for (dx, dz), yaw in FACES:
            if (c[0] + dx, c[1] + dz) in outside:
                MS._at(s, "c_rw_merlons", c[0], c[1], h[c], yaw)


def _room(name, kind, title, mood="noon"):
    m = S.Map(name, WX, "river_valley", kind, title, mood)
    s = m.s
    s.d = D
    s.exits = {"N1": M.side_cells(s, "N", 11), "S1": M.side_cells(s, "S", 11)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    return m, s


def _finish(m, s, b, h, skin, water, solid=(), arena=(11, 10), r=2, ladders=(), dress=None):
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        s.surfaces[c] = {Blocks.GRASS: "grass", Blocks.DRY: "dry", Blocks.ROAD: "dry", Blocks.WOOD: "dry"}.get(skin.get(c), "stone")
    MS.solid(s, sorted(set(solid) | set(water)))
    for c in sorted(water):
        MS.S_hang(s, "c_pc_water1", *c)
    for model, low, high, yaw in ladders:
        _ladder(s, model, low, high, yaw)
    s.road |= {c for c, k in skin.items() if k == Blocks.ROAD}
    if dress:
        dress()
    m.finish(arena, arena_r=r, planting=False)


def build_bridge_tower(name):
    """The Bridge Tower (owner 2026-12-30, layout B "broken middle arch": the whole room is the bridge). A broad stone bridge fills
    the room, the river all round it; its middle arch has fallen, and a timber trestle, lower than the deck, carries the way over the
    gap. The fallen arch lies in the water to the north-east as a slab sloping down to the river; rubble heaps stand in the shallows.
    Beyond the gap the toll tower stands over the way, its gate passage through it; pier bastions jut from the deck at either end.
    Two smaller towers stand on rocky hills in the river west and east of the toll tower, skybridges joining them to it (owner, from
    a tower-on-a-rock reference: the hills and the small towers only). Fight tiers: the deck and its bastion (7), the broken edges
    (6), the trestle (5), the rubble (4), the fallen arch (3-6), the hills (8), the small towers' tops and the skybridges (13)."""
    m, s = _room(name, "battle", "The Bridge Tower")
    DECK, EDGE, TRESTLE, RUBBLE, PARAPET, TOWER = 7, 6, 5, 4, 8, 30
    FAN = {}                                                                                            # the fallen arch's heap, drawn by hand
    for z, row in enumerate(("...", "54.", "653", "664", "653", "54.", "4..")):
        for i, ch in enumerate(row):
            if ch != ".":
                FAN[(18 + i, z)] = int(ch)
    h, skin, water = {}, {}, set()
    cx, cz = 11, 15
    for x in range(WX):
        for z in range(D):
            c = (x, z)
            deck = 5 <= x <= 17 and (z <= 8 or z >= 12)
            if deck:
                lv, sk = (EDGE if z in (8, 12) else DECK), Blocks.ROAD if 10 <= x <= 12 else Blocks.STONE
                if x in (5, 17) and z not in (8, 12):
                    lv = PARAPET                                                                        # the parapets
            elif 8 <= x <= 14 and 9 <= z <= 11:
                lv, sk = TRESTLE, Blocks.WOOD                                                           # the trestle over the gap
            elif 1 <= x <= 4 and 3 <= z <= 7:
                lv, sk = DECK, Blocks.STONE                                                             # the pier bastion
            elif FAN.get((x, z)):
                lv, sk = FAN[(x, z)], Blocks.STONE                                                      # the fallen arch, a rubble fan
            elif 5 <= x <= 7 and 9 <= z <= 10 or 15 <= x <= 17 and 10 <= z <= 11:
                lv, sk = RUBBLE, Blocks.STONE                                                           # rubble in the shallows
            else:
                lv, sk = WET, Blocks.DRY
                water.add(c)
            h[c], skin[c] = lv, sk
    for z in range(3, 8):                                                                               # the bastions open off the deck
        h[(5, z)] = DECK
    for z in range(2, 6):
        h[(17, z)] = DECK                                                                               # where the arch broke away
    extra, ladders = [], []
    # two small towers on rocky hills, unlike each other: west a long high outcrop and the taller tower, east a low knoll and a squat one
    for hx, hz, stretch, reach, top, hill, tall, sky, lad in ((2, 13, 0.7, 4.4, 2.6, 9, 24, 13, "c_lad_9_13"),
                                                              (20, 17, 1.0, 3.2, 2.2, 7, 18, 11, "c_lad_7_11")):
        door = (hx + 1, hz) if hx < 11 else (hx - 1, hz)
        for x in range(WX):
            for z in range(8, D):
                r = math.hypot(x - hx, (z - hz) * stretch)
                if (x, z) not in water or r > reach - M.hsh(name, "hl", x // 2, z // 3) % 3 * 0.5:
                    continue
                water.discard((x, z))
                if abs(x - hx) <= 1 and abs(z - hz) <= 1:
                    if (x, z) == (hx, hz) or (x, z) == door:
                        h[(x, z)], skin[(x, z)] = sky, Blocks.WOOD                                      # the tower's floor and its door
                        if (x, z) == door:
                            extra += [(x, layer, z, Blocks.STONE) for layer in range(sky + 5, tall + 1)]
                    else:
                        h[(x, z)], skin[(x, z)] = tall - (x + z) % 2 * 2, Blocks.STONE                  # the tower's walls, open-topped
                elif r <= top:
                    h[(x, z)], skin[(x, z)] = hill, Blocks.GRASS                                        # the hilltop round its foot
                else:
                    h[(x, z)], skin[(x, z)] = hill - 3 - M.hsh(name, "hr", x // 3, z // 3) % 2, Blocks.GRASS  # skirts, broad blocks
        inner = hx + 2 if hx < 11 else hx - 2
        for x in range(min(inner, 11), max(inner, 11) + 1):                                             # the skybridge to the main tower
            if abs(x - 11) > 4 - abs(hz - 15):
                extra.append((x, sky, hz, Blocks.WOOD))
        ladders.append((lad, (inner, hz + 1), (inner, hz), 0))
    for (ox, oz), rows in (((0, 0), ("4432", "432.", "32..")), ((0, 18), ("3...", "43..", "543.")),
                           ((19, 9), ("..23", ".234", "2344", ".234", "..23"))):
        for dz, row in enumerate(rows):                                                                 # compact rubble heaps at the edges, drawn by hand
            for dx, ch in enumerate(row):
                c = (ox + dx, oz + dz)
                if ch != "." and c in water:
                    water.discard(c)
                    h[c], skin[c] = int(ch), Blocks.GRASS
    tower = {(x, z) for x in range(WX) for z in range(D) if abs(x - cx) <= 3 and abs(z - cz) <= 2 and abs(x - cx) + abs(z - cz) <= 4}
    for c in tower:
        if 10 <= c[0] <= 12:
            extra += [(c[0], layer, c[1], Blocks.STONE) for layer in range(DECK + 5, TOWER - 6)]       # the gate vault
        else:
            h[c], skin[c] = TOWER - M.hsh(name, "tw", *c) % 3 * 3, Blocks.STONE                          # the toll tower
    b = _raise(h, skin, extra)
    smalls = ((2, 13, 24, 13), (20, 17, 18, 11))

    def dress():
        built = {c for c in h if skin[c] == Blocks.STONE and (5 <= c[0] <= 17 and (c[1] <= 8 or c[1] >= 12) or 1 <= c[0] <= 4 and 3 <= c[1] <= 7)}
        built |= tower | {c for hx, hz, _t, _s in smalls for c in h if abs(c[0] - hx) <= 1 and abs(c[1] - hz) <= 1 and skin[c] == Blocks.STONE}
        rings = {c for hx, hz, _t, _s in smalls for c in h if abs(c[0] - hx) <= 1 and abs(c[1] - hz) <= 1 and skin[c] == Blocks.STONE}
        _masonry(s, b, built, name, caps={c for c in built if h[c] == PARAPET} | rings)
        MS._at(s, "c_bf_shed", 2, 5, DECK, 1)                                                           # the toll keeper's shed on the bastion
        MS.solid(s, [(2, 5), (3, 5)])
        deck = {c for c in h if h[c] in (DECK, EDGE, TRESTLE) and skin[c] in (Blocks.STONE, Blocks.WOOD) and c not in tower}
        _clutter(s, h, deck, name, ("c_q_blocks", "c_rv_planks_a", "c_q_blocks", "c_rv_planks_b"), 6)   # fallen arch stones, repair timber
        _clutter(s, h, {c for c in h if skin[c] == Blocks.STONE and h[c] <= RUBBLE + 2 and c not in built}, name, ("c_q_blocks",), 3)
        _planking(s, b, {c for c in h if skin[c] == Blocks.WOOD and 8 <= c[0] <= 14 and 9 <= c[1] <= 11})
        _merlons(s, h, {c for c in tower if not 10 <= c[0] <= 12}, {c for c in h if c not in tower}, name)
        for hx, hz, tall, sky in smalls:
            MS._at(s, "c_rw_cone3", hx, hz, tall, M.hsh(name, "sc", hx) % 4)
            inner = hx + 2 if hx < 11 else hx - 2
            for x in range(min(inner, 11), max(inner, 11) + 1):
                if abs(x - 11) > 4 - abs(hz - 15):
                    MS._at(s, "c_lv_rail", x, hz, sky, 0)
                    MS._at(s, "c_lv_rail", x, hz, sky, 2)
                    MS._at(s, "c_sh_plank", x, hz, sky, 1)
        _rock(s, h, {c for c in h if skin[c] == Blocks.STONE and c not in built}, name)
        for c, model, yaw in (((2, 4), "c_f_crates", 0), ((3, 6), "c_f_casks", 1), ((1, 7), "c_brazier", 0), ((14, 2), "c_cart", 1),
                              ((7, 16), "c_f_sacks", 0), ((15, 18), "c_f_goods", 2), ((6, 2), "c_f_casks", 2), ((16, 14), "c_f_crates", 3)):
            MS._at(s, model, c[0], c[1], h[c], yaw)
            MS.solid(s, [c])
        MS._at(s, "c_hk_banner", 1, 3, h[(1, 3)], 0)
        _plant(s, h, {c for c in h if skin[c] == Blocks.GRASS}, name, every=5)
        _shore(s, h, water, name, share=2)
        S.scatter_cover(s, grass_share=0.35, stone_share=0.04)
    _finish(m, s, b, h, skin, water, arena=(11, 4), ladders=ladders, dress=dress)


def build_water_castle(name):
    """The Water Castle (owner 2026-12-30, layout B "moated castle, four towers"). The whole room is the castle on its rock in the
    river: a moat round the edge, wider on the east; curtain walls with a wall-walk; four round corner towers of different heights;
    a gatehouse over the north way in and a drawbridge at the south; the bailey open in the middle (owner: no keep).
    Fight tiers: the rock (2), the bailey (5), the stairs (6-7), the wall-walk (8)."""
    m, s = _room(name, "elite", "The Water Castle", "dusk")
    ROCK, BAILEY, WALK = 2, 5, 8
    h, skin, water = {}, {}, set()
    for x in range(WX):
        for z in range(D):
            c = (x, z)
            moat = x == 0 or z == 0 or z == 20 or x >= 21 or (x == 1 and 12 <= z <= 16) or (x == 20 and 6 <= z <= 13)
            if moat and not (10 <= x <= 12 and z in (0, 20)):
                h[c], skin[c] = WET, Blocks.DRY
                water.add(c)
            elif x in (2, 3, 18, 19) and 2 <= z <= 18 or z in (2, 3, 17, 18) and 2 <= x <= 19:
                h[c], skin[c] = WALK, Blocks.STONE                                                      # the curtain wall and its walk
            elif 4 <= x <= 17 and 4 <= z <= 16:
                h[c], skin[c] = BAILEY, (Blocks.ROAD if 10 <= x <= 12 else Blocks.GRASS)                # the bailey, a road gate to gate
            else:
                h[c], skin[c] = ROCK, Blocks.GRASS                                                      # the castle's green bank
    for (cx, cz), top in (((3, 3), 18), ((18, 3), 17), ((3, 17), 15), ((18, 17), 22)):                  # the round corner towers
        for dx in range(-2, 3):
            for dz in range(-2, 3):
                if abs(dx) + abs(dz) < 3:
                    h[(cx + dx, cz + dz)], skin[(cx + dx, cz + dz)] = top, Blocks.STONE
    for x0 in (8, 13):                                                                                  # the gatehouse's towers
        for x in (x0, x0 + 1):
            for z in range(1, 5):
                h[(x, z)], skin[(x, z)] = 15, Blocks.STONE
    extra = []
    for z, lv in ((0, 3), (1, 3), (2, 4), (3, 4), (4, BAILEY)):                                         # the north gate passage, vaulted
        for x in (10, 11, 12):
            h[(x, z)], skin[(x, z)] = lv, Blocks.ROAD
            if 1 <= z <= 3:
                extra += [(x, layer, z, Blocks.STONE) for layer in range(lv + 5, 16)]
    for z, lv, sk in ((17, BAILEY, Blocks.ROAD), (18, BAILEY, Blocks.ROAD), (19, 4, Blocks.WOOD), (20, 4, Blocks.WOOD)):
        for x in (10, 11, 12):                                                                          # the south gate and the drawbridge
            h[(x, z)], skin[(x, z)] = lv, sk
            water.discard((x, z))
            if z in (17, 18):
                extra += [(x, layer, z, Blocks.STONE) for layer in range(BAILEY + 4, WALK + 2)]
    for xs, zs in (((4, 5), (10, 9, 8, 7)), ((16, 17), (10, 11, 12, 13))):                             # stairs up to the wall-walk
        for lv, z in zip((6, 7), zs):
            for x in xs:
                h[(x, z)], skin[(x, z)] = lv, Blocks.STONE
    b = _raise(h, skin, extra)
    towers = (((3, 3), 18), ((18, 3), 17), ((3, 17), 15), ((18, 17), 22))

    def dress():
        stone = {c for c in h if skin[c] == Blocks.STONE and h[c] > ROCK}
        _masonry(s, b, stone, name)
        for c, yaw in (((5, 5), 1), ((16, 15), 3)):                                                     # lean-to sheds against the curtain
            MS._at(s, "c_bf_shed", c[0], c[1], BAILEY, yaw)
            MS.solid(s, [c, (c[0], c[1] + (1 if yaw == 1 else -1))])
        bailey = {c for c in h if h[c] == BAILEY and max(abs(c[0] - 11), abs(c[1] - 10)) > 3}
        _clutter(s, h, bailey, name, ("c_f_crates", "c_f_casks", "c_f_sacks", "c_woodstack", "c_bh_hay"), 8, solid=True)
        walk = {c for c in stone if h[c] == WALK}
        outside = {c for c in h if h[c] <= ROCK}
        _merlons(s, h, walk, outside, name)
        gate = {(x, z) for x in (8, 9, 13, 14) for z in range(1, 5)}
        _merlons(s, h, {c for c in gate if c[1] == 1 or c[0] in (8, 14)}, outside | {(x, 0) for x in range(WX)} | {(7, z) for z in range(5)} | {(15, z) for z in range(5)}, name)
        for (x, z), top in towers:
            MS._at(s, "c_rw_cone5", x, z, top, M.hsh(name, "cn", x, z) % 4)
        MS._at(s, "c_tg_portcullis", 11, 1, 3, 0)
        MS._at(s, "c_tg_portcullis", 11, 18, BAILEY, 2)
        for x in (10, 12):
            MS._at(s, "c_tg_chain", x, 19, 4, 1 if x == 12 else 3)
        for c, model, yaw in (((7, 13), "c_well", 0), ((14, 6), "c_cart", 1), ((5, 5), "c_f_casks", 0), ((16, 15), "c_f_crates", 2),
                              ((6, 15), "c_f_sacks", 1), ((15, 5), "c_f_rack", 0), ((9, 8), "c_brazier", 0), ((13, 12), "c_brazier", 0)):
            MS._at(s, model, c[0], c[1], h[c], yaw)
            MS.solid(s, [c])
        for c in ((9, 1), (13, 1)):
            MS._at(s, "c_hk_banner", c[0], c[1], h[c], 0)
        for c, model, yaw in (((16, 6), "c_f_anvil", 0), ((5, 11), "c_woodstack", 1), ((16, 13), "c_bh_hay", 0), ((8, 15), "c_f_goods", 2),
                              ((6, 6), "c_stall_bread", 1), ((4, 15), "c_f_chest", 0), ((17, 10), "c_f_casks", 3)):
            MS._at(s, model, c[0], c[1], h[c], yaw)
            MS.solid(s, [c])
        _plant(s, h, {c for c in h if skin[c] == Blocks.GRASS and h[c] == ROCK}, name, every=4)
        _plant(s, h, {c for c in h if skin[c] == Blocks.GRASS and h[c] == BAILEY and max(abs(c[0] - 11), abs(c[1] - 10)) > 3},
               name, trees=("c_tree_young", "cypress"), every=9)
        _shore(s, h, water, name, share=2)
        S.scatter_cover(s, grass_share=0.35, stone_share=0.04)
    _finish(m, s, b, h, skin, water, arena=(11, 10), dress=dress)


def build_slip(name):
    """The Beached Wreck (owner 2026-12-30, layout A "beached, cut-away side", after a reference of a wrecked galleon on a sand
    base). The room is one great ship run aground across it, bow to the west buried in a sand dune, stern to the east standing high.
    Her north side is torn away amidships, so the lower deck lies open to the sand like a dollhouse; the main deck runs along the
    south half and climbs by a broad stair to the quarterdeck, a second floor that roofs the lower deck's after cabin. Sand spills
    through a breach in her bow; rocks pile on the shore to the south-east; the river laps two corners.
    Fight tiers: the sand (2), the lower deck (3), the bow (4-5), the main deck (6), the quarterdeck (10)."""
    m, s = _room(name, "miniboss", "The Beached Wreck", "dusk")
    SAND, LOWER, BOW, MAIN, QUARTER, STERN = 2, 3, 4, 7, 12, 18
    h, skin, water = {}, {}, set()
    hw = lambda x: {1: 1, 2: 2, 3: 3, 4: 4, 5: 5}.get(x, 6)                                                    # the hull's half width, pointed at the bow
    hull = {(x, z) for x in range(1, 22) for z in range(10 - hw(x), 11 + hw(x))}
    for x in range(WX):
        for z in range(D):
            c = (x, z)
            if (x >= 19 and z <= 3) or (x <= 3 and z >= 17):
                h[c], skin[c] = WET, Blocks.DRY                                                         # the river at two corners
                water.add(c)
            elif c in hull:
                continue
            else:
                dune = x <= 7 and 2 <= z <= 18 and abs(z - 10) <= 8 - x // 2                             # the dune burying her bow
                edge = min(x, WX - 1 - x, z, D - 1 - z) <= 1 + M.hsh(name, "gr", x // 3, z // 3) % 2
                h[c], skin[c] = (SAND + 1 if dune else SAND), (Blocks.GRASS if edge and not dune else Blocks.DRY)  # sand, grass round it
    for x, z in hull:
        side = abs(z - 10) == hw(x)
        if x <= 6:
            lv = BOW + (x >= 5 and z >= 10) + (x >= 6 and z >= 10)                                                 # the buried bow, a step up to the main deck
            lv = lv + 3 if side else lv
        elif x <= 13:
            lv = LOWER if z <= 9 else MAIN                                                              # torn open to the north: the lower deck
            if side:
                lv = (MAIN if x % 2 == 0 else LOWER) if z < 10 else MAIN + 3                            # rib stubs on the torn side, bulwark on the other
        else:
            lv = QUARTER + 3 if side else QUARTER                                                       # the quarterdeck
        if x == 21:
            lv = STERN                                                                                  # the stern's tall transom
        h[(x, z)], skin[(x, z)] = lv, Blocks.WOOD
    for x in range(14, 19):                                                                             # the after cabin, open to the lower deck
        for z in range(5, 10):
            h[(x, z)] = LOWER
    for x, lv in ((10, 8), (11, 9), (12, 10), (13, 11)):                                                           # the broad stair to the quarterdeck
        for z in (13, 14):
            h[(x, z)] = lv
    for x in (1, 2, 3, 4):                                                                                 # the breach in her bow, sand spilling in
        for z in range(11, 16):
            if (x, z) in hull:
                h[(x, z)], skin[(x, z)] = SAND + 1, Blocks.DRY
    masts = (((4, 10), "c_rw_mast10"), ((9, 11), "c_rw_mast20"), ((17, 11), "c_rw_mast26"))             # a broken stump at the bow, two masts
    for x0, z0, top in ((17, 16, 5), (19, 16, 7), (21, 15, 6), (19, 18, 4), (21, 18, 5), (15, 18, 3)):  # rocks on the shore, in 2x2 blocks
        for x in (x0, x0 + 1):
            for z in (z0, z0 + 1):
                if 0 <= x < WX and 0 <= z < D and (x, z) not in hull and (x, z) not in water:
                    h[(x, z)], skin[(x, z)] = top, Blocks.STONE
    extra = [(x, QUARTER, z, Blocks.WOOD) for x in range(14, 19) for z in range(5, 10) if abs(z - 10) < hw(x)]
    b = _raise(h, skin, extra)
    rocks = {c for c in h if skin[c] == Blocks.STONE}

    def dress():
        wood = {c for c in h if skin[c] == Blocks.WOOD or (h[c] >= MAIN and skin[c] != Blocks.STONE)}
        _planking(s, b, wood, windows={(21, z) for z in range(6, 15)}, decks=[((x, z), QUARTER) for x, _l, z, _k in extra])
        for c, model in masts:
            MS._at(s, model, c[0], c[1], h[c], 0)
        MS._at(s, "c_rw_wheel", 18, 12, QUARTER, 1)                                                     # the wheel, facing the bow
        for c in ((21, 5), (21, 15)):
            MS._at(s, "c_rw_lantern", c[0], c[1], STERN, 1)
        _rock(s, h, rocks, name)
        for c, model, yaw in (((8, 2), "c_rv_planks_a", 1), ((12, 3), "c_rv_planks_b", 0), ((6, 17), "c_rv_planks_a", 2),
                              ((3, 9), "c_rv_planks_b", 3), ((14, 2), "c_sh_plank", 1), ((10, 6), "c_f_chest", 2),
                              ((12, 7), "c_f_casks", 0), ((16, 6), "c_f_crates", 1), ((6, 3), "c_fallen_sail", 0),
                              ((19, 19), "c_rv_planks_b", 0), ((22, 9), "c_boulder_b", 1)):
            if c not in s.taken and c not in s.reserved:
                MS._at(s, model, c[0], c[1], h[c], yaw)
        MS.solid(s, [c for c, _m in masts] + [(18, 12), (10, 6), (12, 7), (16, 6)])
        for c, model, yaw in (((13, 18), "c_wt_ashes", 0), ((12, 19), "c_f_sacks", 1), ((5, 1), "c_f_crates", 0),
                              ((16, 1), "c_f_casks", 1), ((17, 2), "c_boat", 1), ((7, 19), "c_f_chest", 2), ((2, 4), "c_woodstack", 0)):
            if c not in s.taken and c not in s.reserved:
                MS._at(s, model, c[0], c[1], h[c], yaw)
                MS.solid(s, [c])
        for c, model, yaw in (((2, 1), "c_bf_shed", 2), ((5, 0), "c_sh_nets", 0), ((20, 2), "c_sh_pile", 1), ((1, 19), "c_sh_pile", 0)):
            MS._at(s, model, c[0], c[1], h[c], yaw)                                                     # the salvagers' hut, nets and moorings
            MS.solid(s, [c])
        sand = {c for c in h if skin[c] == Blocks.DRY and c not in water and abs(c[0] - 10) + abs(c[1] - 7) > 3}
        _clutter(s, h, sand, name, ("c_rv_planks_a", "c_rv_planks_b", "c_sh_plank"), 4)                  # her timbers strewn on the sand
        _clutter(s, h, sand, name, ("c_f_crates", "c_f_casks", "c_f_sacks"), 13, solid=True)              # her cargo washed up
        decks = {c for c in h if skin[c] == Blocks.WOOD and h[c] in (LOWER, MAIN, QUARTER) and abs(c[0] - 10) + abs(c[1] - 7) > 2}
        _clutter(s, h, decks, name, ("c_rv_planks_b", "c_rv_planks_a", "c_f_casks", "c_f_crates"), 5)    # her decks littered as she lay
        wood = {c for c in h if skin[c] == Blocks.WOOD or (h[c] >= MAIN and skin[c] != Blocks.STONE)}
        for c in sorted(wood):                                                                          # dark, rotting boards over every deck
            r = M.hsh(name, "dk", *c) % 10
            MS._at(s, "c_rw_deck%d" % (0 if r < 5 else 2 if r < 8 else 1 if r < 9 else 3), c[0], c[1], h[c], M.hsh(name, "dy", *c) % 2 * 2)
            for (dx, dz), yaw in FACES:                                                                 # weed hung down her sides by the tide
                if h.get((c[0] + dx, c[1] + dz), 0) < h[c] - 3 and (c[0] + dx, c[1] + dz) not in wood and M.hsh(name, "wd", c[0], c[1], yaw) % 2 == 0:
                    MS._at(s, "c_rw_weed", c[0], c[1], h[c], yaw)
        for x, lv, z, _k in extra:                                                                      # the quarterdeck over the cabin
            MS._at(s, "c_rw_deck%d" % (M.hsh(name, "qd", x, z) % 3), x, z, h[(x, z)] + (lv - h[(x, z)]), 0)
        for c in sorted(wood):                                                                          # grass and ferns rooted in the rot
            if c not in s.taken and c not in s.reserved and abs(c[0] - 10) + abs(c[1] - 7) > 2 and M.hsh(name, "dw", *c) % 5 == 0:
                MS._at(s, ("c_fern", "c_wf_ferns", "c_fern")[M.hsh(name, "dw2", *c) % 3], c[0], c[1], h[c], M.hsh(name, "dy3", *c) % 4)
        _plant(s, h, {c for c in h if skin[c] == Blocks.GRASS}, name, every=5)
        _shore(s, h, water, name, share=2)
        S.scatter_cover(s, grass_share=0.35, stone_share=0.05)
    _finish(m, s, b, h, skin, water, arena=(10, 7), r=2, dress=dress)


BUILDERS = {"river_1": build_bridge_tower, "river_2": build_water_castle, "river_3": build_slip}

if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(BUILDERS)):
        BUILDERS[n](n)
