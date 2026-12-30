"""Deep Forest fight rooms remade as landmarks (owner, 2026-12-30: ideas with Pinterest references, picked the hollow oak treehouse and the
treetop village; layouts B and A): forest_3 The Hollow Oak (miniboss_1), forest_4 The Outlaw Treetops (miniboss_2). Built to the
landmark rule (docs/exploration/set_dressing_rules.md section 8): the room is the landmark. Slots in tools/scenes/showcase_slots.json.
Run: python tools/scenes/forest_rooms.py [name ...]
"""
import math
import sys

from field_rooms import WX, D, S, M, MS, Blocks, _raise, _ladder
from river_rooms import _rock

TREES = ("c_tree_tall", "c_tree_broad", "c_tree_young", "c_tree_tall", "c_tree_dead")

WET = 1                                                                               # the bog's bed; the water model hangs on it


def _wood(s, h, cells, name, keep_off=()):
    """Trees thick on the room's rim and few inside, so the landform, the giants and the huts read; ferns and flowers between."""
    for c in sorted(cells):
        if c in s.taken or c in s.reserved or c in s.road or c in keep_off:
            continue
        rim = min(c[0], c[1], WX - 1 - c[0], D - 1 - c[1]) <= 1
        r = M.hsh(name, "wood", *c) % 100
        if r < (30 if rim else 5):
            MS._at(s, TREES[M.hsh(name, "tk", *c) % len(TREES)], c[0], c[1], h[c], M.hsh(name, "ty", *c) % 4)
            MS.solid(s, [c])
        elif r < 52:
            MS._at(s, ("c_fern", "c_fern", "c_flowers_a", "c_wf_ferns")[M.hsh(name, "fk", *c) % 4], c[0], c[1], h[c], M.hsh(name, "fy", *c) % 4)


def _room(name, kind, title, mood="dusk"):
    m = S.Map(name, WX, "deep_forest", kind, title, mood)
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


def _deck(extra, cells, layer):
    extra += [(x, layer, z, Blocks.WOOD) for x, z in cells]


def _lad(s, model, low, low_lv, high):
    """A ladder whose foot may stand on a deck: low is (x, z) and the level it stands on; high is a ground or deck cell key."""
    MS.S_hang(s, model, low[0], low[1], 0 if high[1] < low[1] else 2 if high[1] > low[1] else 3 if high[0] < low[0] else 1)   # c_lad_a_b spans levels a-b
    foot = low if s.h.get(low) == low_lv else (1000 + low[0], low[1])
    s.ladders.append((foot, high))
    s.taken.add(low)


def _crown(extra, cx, cz, r, base, top, skip):
    """A leaf crown over (cx, cz): rounded, thickest in the middle; cells in `skip` (they hold a deck already) are left out."""
    for x in range(int(cx - r), int(cx + r) + 1):
        for z in range(int(cz - r), int(cz + r) + 1):
            d = math.hypot(x - cx, z - cz)
            if 0 <= x < WX and 0 <= z < D and d <= r and (x, z) not in skip:
                lo = base + int(d / r * 3)
                extra += [(x, layer, z, Blocks.GRASS) for layer in range(lo, top - int(d / r * 2) + 1)]


LADDERS = sorted({tuple(int(v) for v in f[6:-5].split("_")) for f in __import__("os").listdir(
    __import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), "..", "..", "art", "kit", "props", "map"))
    if f.startswith("c_lad_") and f.endswith(".gltf") and f[6:-5].replace("_", "").isdigit()})


def _rise(low, want=(4, 5, 3, 6)):
    """The top of an existing ladder model from `low`, nearest the wanted rises first."""
    for r in want:
        if (low, low + r) in LADDERS:
            return low + r
    raise ValueError("no ladder from %d" % low)


def _land(name, hills, dells=(), base=2):
    """Forest floor shaped as landforms: each hill (cx, cz, top, flat, step) is flat to `flat` and falls a level every `step` tiles,
    so the terraces come in broad bands; 3x3 patches drop a level now and then so no band is a ring; dells (cx, cz, r, floor) are
    hollows cut down to `floor`."""
    h = {}
    for x in range(WX):
        for z in range(D):
            lv = base
            for cx, cz, top, flat, step in hills:
                lv = max(lv, top - int(max(0.0, math.hypot(x - cx, z - cz) - flat) / step))
            if lv > base and M.hsh(name, "land", x // 3, z // 3) % 4 == 0:
                lv -= 1
            for cx, cz, r, floor in dells:
                if math.hypot(x - cx, z - cz) <= r:
                    lv = min(lv, floor)
            h[(x, z)] = lv
    return h


def _plates(rects, base=2):
    """Land drawn by hand as broad plateaus: (x0, z0, x1, z1, level) rectangles laid in order over `base`."""
    h = {(x, z): base for x in range(WX) for z in range(D)}
    for x0, z0, x1, z1, lv in rects:
        for x in range(x0, x1 + 1):
            for z in range(z0, z1 + 1):
                h[(x, z)] = lv
    return h


def _road(h, cap=None):
    """The road x10-12, N1 to S1: one level across and at most one level a tile along, so it is walked with jump 1."""
    for z in range(D):
        lv = min(h[(x, z)] for x in (10, 11, 12))
        if cap:
            lv = min(lv, cap(z))
        for x in (10, 11, 12):
            h[(x, z)] = lv
    for _ in range(3):
        for z in list(range(1, D)) + list(range(D - 2, -1, -1)):
            for zz in (z - 1, z + 1):
                if 0 <= zz < D and h[(11, z)] > h[(11, zz)] + 1:
                    for x in (10, 11, 12):
                        h[(x, z)] = h[(11, zz)] + 1


def _root(h, skin, cells, start):
    """A root ridge from a collar at `start`, down a level every two tiles until it meets the ground."""
    for i, c in enumerate(cells):
        lv = start - (i + 1) // 2
        if lv <= h[c]:
            break
        h[c], skin[c] = lv, Blocks.WOOD


def build_hollow_oak(name):
    """The Hollow Oak (owner 2026-12-30, layout B "oak in the NW, roots spill east"; then "need more landscaping"). One giant oak
    crowns a hill in the north-west quarter and towers over the room; outlaws live in it. The land falls from the oak's hill in broad
    terraces to a dell in the middle of the room, the fight's floor; a rocky outcrop rises in the south-east and a rise in the
    north-east. The road N1-S1 is cut down through the hill's shoulder as a holloway. The oak's foot flares into a root collar and its
    trunk steps in at a shoulder; the crown is to be a model. Roots run out as ridges: a great limb lies east across the holloway as an
    arch and runs down the terraces; a root runs south, another west. A den is hollowed in the collar, open to the south. A platform juts
    east from the collar and a lookout from the shoulder, reached by ladders.
    Fight tiers: the dell (2), the terraces (3-7), the roots and the limb, the collar (11), the platform and the shoulder (16),
    the lookout (22)."""
    m, s = _room(name, "miniboss", "The Hollow Oak")
    CX, CZ = 3.5, 3.5
    h = _plates(((0, 0, 9, 9, 7), (9, 0, 9, 7, 6), (0, 10, 8, 12, 6), (0, 13, 8, 16, 5), (0, 17, 4, 20, 4), (5, 17, 8, 20, 3),   # the oak's hill, stepping south
                 (13, 0, 16, 4, 5), (17, 0, 22, 5, 6), (13, 5, 16, 7, 4), (17, 6, 22, 9, 6), (19, 10, 22, 12, 5), (17, 10, 18, 12, 4),        # the north-east rise
                 (17, 13, 18, 16, 3), (13, 17, 16, 20, 3),                                          # round the dell
                 (19, 13, 22, 16, 4), (17, 17, 18, 20, 4), (19, 17, 19, 20, 5), (20, 17, 22, 20, 6),                    # the south-east outcrop
                 (10, 0, 12, 4, 5), (10, 5, 12, 7, 4), (10, 8, 12, 12, 3), (10, 13, 12, 20, 2)))                       # the holloway
    skin = {c: (Blocks.ROAD if 10 <= c[0] <= 12 else Blocks.GRASS) for c in h}
    for c in h:
        if c[0] >= 19 and c[1] >= 13:
            skin[c] = Blocks.STONE                                                                      # the outcrop's rock
    HILL = 7
    COLLAR = HILL + 4
    SHOULDER, TRUNK = _rise(COLLAR), 27
    extra, water, decked, trunk = [], set(), set(), set()
    for x in range(10):
        for z in range(10):
            d = math.hypot(x - CX, z - CZ)
            if d <= 2.6:
                h[(x, z)], skin[(x, z)] = SHOULDER, Blocks.WOOD                                          # under the trunk (a model)
                trunk.add((x, z))
            elif d <= 3.6:
                h[(x, z)], skin[(x, z)] = SHOULDER, Blocks.WOOD                                          # the shoulder where it steps in
            elif d <= 5.0:
                h[(x, z)], skin[(x, z)] = COLLAR, Blocks.WOOD                                            # the flared root collar
    for c in [(x, z) for x in (2, 3, 4) for z in (7, 8)]:                                               # the den hollowed in the collar
        h[c], skin[c] = HILL, Blocks.DRY
        extra.append((c[0], COLLAR, c[1], Blocks.WOOD))
        decked.add(c)
    for z in (8, 9):                                                                                    # the fallen limb, east over the holloway
        for x in range(8, 18):                                                                          # and down over the dell to the rise, a log
            lv = COLLAR if x <= 12 else COLLAR - (x - 12)
            if x in (8, 9):
                h[(x, z)], skin[(x, z)] = lv, Blocks.WOOD
            elif lv > h[(x, z)] + 3:
                extra.append((x, lv, z, Blocks.WOOD))
                decked.add((x, z))
    plat = [(x, z) for x in (9, 10) for z in (0, 1, 2)]
    look = [(x, z) for x in (7, 8) for z in (5, 6)]
    LOOK = _rise(SHOULDER, (6, 5, 7, 4))
    _deck(extra, plat, SHOULDER)                                                                        # the platform off the collar
    _deck(extra, look, LOOK)                                                                            # the lookout off the shoulder
    decked |= set(plat) | set(look)
    b = _raise(h, skin, extra)

    def dress():
        _lad(s, "c_lad_%d_%d" % (COLLAR, SHOULDER), (8, 2), COLLAR, (1009, 2))
        _lad(s, "c_lad_%d_%d" % (COLLAR, SHOULDER), (8, 4), COLLAR, (7, 4))
        _lad(s, "c_lad_%d_%d" % (SHOULDER, LOOK), (6, 5), SHOULDER, (1007, 5))
        MS._at(s, "c_fo_crown_oak", 3, 3, SHOULDER, 0)                                                  # the giant, trunk and crown
        MS.solid(s, sorted(trunk))
        MS._at(s, "c_fo_hollow", 3, 7, COLLAR, 0)                                                       # the hollow over the den
        for cells, lv in ((plat, SHOULDER), (look, LOOK), ([(x, z) for x in (2, 3, 4) for z in (7, 8)], COLLAR)):
            for c in cells:
                MS._at(s, "c_board", c[0], c[1], lv, 0)
        MS._at(s, "c_fo_hut1", 10, 0, SHOULDER, 1)
        MS._at(s, "c_fo_hut0", 8, 6, LOOK, 2)
        for c, yaw in (((10, 1), 1), ((10, 2), 1), ((9, 2), 2), ((10, 2), 2), ((7, 6), 2)):
            MS._at(s, "c_fo_rail", c[0], c[1], SHOULDER if c[0] >= 9 else LOOK, yaw)
        for c, model, yaw in (((3, 8), "c_wt_ashes", 0), ((2, 8), "c_bh_hay", 1), ((4, 8), "c_f_chest", 3)):   # the den: a fire, bedding, the loot
            MS._at(s, model, c[0], c[1], HILL, yaw)
            s.taken.add(c)
        for c, model, yaw in (((16, 10), "c_woodstack", 1), ((13, 15), "c_f_casks", 0), ((16, 15), "c_f_crates", 2), ((14, 9), "c_log", 0)):
            MS._at(s, model, c[0], c[1], h[c], yaw)
            MS.solid(s, [c])
        grass = {c for c in h if skin[c] == Blocks.GRASS and c not in decked}
        _wood(s, h, grass, name, keep_off={c for c in h if math.hypot(c[0] - 14, c[1] - 12) < 3 or math.hypot(c[0] - 3.5, c[1] - 3.5) < 7})
        _rock(s, h, {c for c in h if skin[c] == Blocks.STONE}, name)
    _finish(m, s, b, h, skin, water, arena=(14, 12), r=2, dress=dress)


def build_treetops(name):
    """The Outlaw Treetops (owner 2026-12-30, layout A "three trunks round a bog island"; the bog turned to forest floor: "why is the
    tree tops on water instead of forest"; then "need more landscaping"). The road runs N1-S1 down a shallow valley between a long
    ridge in the west and a hill in the east, a knoll in the south-east; the land falls to the road in broad terraces, a dell beside it
    the fight's floor. Three giant trunks stand on the high ground, two on the ridge and one on the hill, each flaring into a root collar
    and ringed by a platform of huts; rope bridges join them over the valley. Ladders climb from the collars; all three are whole trees
    (owner: "why is this just a stump"). A fallen trunk lies on the knoll.
    Fight tiers: the valley and the dell (2-4), the terraces (3-6), the collars, the platforms, the lookout."""
    m, s = _room(name, "miniboss", "The Outlaw Treetops")
    h = _plates(((0, 0, 3, 20, 6), (4, 1, 7, 19, 5), (3, 2, 7, 8, 6), (8, 2, 9, 18, 3), (0, 19, 9, 20, 4),       # the west ridge
                 (17, 0, 22, 10, 4), (14, 0, 16, 11, 3), (19, 2, 22, 7, 5),                                             # the east hill
                 (17, 15, 22, 20, 4), (15, 14, 16, 20, 3), (20, 17, 22, 20, 5)))                                        # the south-east knoll
    skin = {c: (Blocks.ROAD if 10 <= c[0] <= 12 else Blocks.GRASS) for c in h}
    T = [(5, 5), (17, 6), (5, 15)]
    extra, water, decked, plan, dl, bridge, trunk = [], set(), set(), [], {}, {}, set()
    for cx, cz in T:
        t0 = h[(cx, cz)]
        low = t0 + 1
        deck = _rise(low)
        plan.append((cx, cz, low, deck))
        for x in range(cx - 4, cx + 5):
            for z in range(cz - 4, cz + 5):
                if not (0 <= x < WX and 0 <= z < D) or 10 <= x <= 12:
                    continue
                d = math.hypot(x - cx, z - cz)
                if d <= 2.4:
                    h[(x, z)], skin[(x, z)] = low, Blocks.WOOD                                          # under the trunk (a model)
                    trunk.add((x, z))
                elif d <= 3.4:
                    h[(x, z)], skin[(x, z)] = max(h[(x, z)], low), Blocks.WOOD                           # the root collar
                else:
                    continue
                if 2.4 < d <= 3.4 and deck - h[(x, z)] >= 4:
                    extra.append((x, deck, z, Blocks.WOOD))                                             # the hut platform round it
                    decked.add((x, z))
                    dl[(x, z)] = (deck, cx, cz)
    (ax, az, al, ad), (bx, bz, bl, bd), (cx3, cz3, cl, cd) = plan
    for x in range(ax + 3, bx - 2):                                                                     # rope bridge: first trunk to second
        lv = round(ad + (bd - ad) * (x - ax - 3) / max(1, bx - 3 - ax - 3))
        for z in (5, 6):
            if (x, z) not in decked:
                extra.append((x, lv, z, Blocks.WOOD))
                decked.add((x, z))
                bridge[(x, z)] = (lv, "c_rope_x")
    for z in range(az + 3, cz3 - 2):                                                                    # rope bridge: first trunk to third
        lv = round(ad + (cd - ad) * (z - az - 3) / max(1, cz3 - 3 - az - 3))
        for x in (5, 6):
            if (x, z) not in decked:
                extra.append((x, lv, z, Blocks.WOOD))
                decked.add((x, z))
                bridge[(x, z)] = (lv, "c_rope_z")
    for k in range(6):                                                                                  # the fallen trunk on the knoll
        for c in ((15 + k, 19 - k // 2), (15 + k, 18 - k // 2)):
            if c in h and not 10 <= c[0] <= 12:
                h[c], skin[c] = h[c] + 1, Blocks.WOOD
    b = _raise(h, skin, extra)

    def dress():
        for cx, cz, low, deck in plan:
            sx = 1 if cx < 11 else -1
            foot = (cx + 3 * sx, cz)
            _lad(s, "c_lad_%d_%d" % (h[foot], deck), foot, h[foot], (1000 + foot[0], foot[1]))
        for i, (cx, cz, low, deck) in enumerate(plan):
            MS._at(s, "c_fo_crown_" + "abc"[i], cx, cz, low, i)                                        # the giants, trunk and crown
        MS.solid(s, sorted(trunk))
        feet = {(cx + 3 * (1 if cx < 11 else -1), cz) for cx, cz, _l, _d in plan}
        for c, (lv, model) in bridge.items():
            MS._at(s, model, c[0], c[1], lv, 0)
        huts = []
        for c, (lv, cx, cz) in sorted(dl.items(), key=lambda kv: M.hsh(name, "hut", *kv[0])):
            near = any(abs(c[0] - o[0]) + abs(c[1] - o[1]) <= 1 for o in list(feet) + list(bridge) + huts)
            if c not in feet and not near and sum(1 for o in huts if dl[o][1:] == (cx, cz)) < 2:
                dx, dz = c[0] - cx, c[1] - cz
                yaw = (0 if dz < 0 else 2) if abs(dz) >= abs(dx) else (3 if dx < 0 else 1)
                MS._at(s, "c_fo_hut%d" % (len(huts) % 3), c[0], c[1], lv, yaw)
                huts.append(c)
            else:
                MS._at(s, "c_board", c[0], c[1], lv, M.hsh(name, "bd", *c) % 4)
        for c, model, yaw in (((13, 9), "c_wt_ashes", 0), ((9, 8), "c_woodstack", 1), ((15, 10), "c_f_casks", 2),
                              ((9, 12), "c_f_crates", 3), ((14, 14), "c_f_sacks", 0)):                     # the outlaws' camp below
            MS._at(s, model, c[0], c[1], h[c], yaw)
            MS.solid(s, [c])
        grass = {c for c in h if skin[c] == Blocks.GRASS and c not in decked}
        _wood(s, h, grass, name, keep_off={c for c in h if math.hypot(c[0] - 13, c[1] - 12) < 3 or min(math.hypot(c[0] - tx, c[1] - tz) for tx, tz in T) < 5})
    _finish(m, s, b, h, skin, water, arena=(13, 12), r=2, dress=dress)


BUILDERS = {"forest_3": build_hollow_oak, "forest_4": build_treetops}

if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(BUILDERS)):
        BUILDERS[n](n)
