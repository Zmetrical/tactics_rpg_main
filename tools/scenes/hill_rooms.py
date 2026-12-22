"""Ruined Hill fight rooms remade as landmarks (owner, 2026-12-22: "next biome", ideas with reference boards, layouts "recommended"):
hill_1 The Broken Spire (battle_1), hill_2 The Burnt Hall (battle_2), hill_3 The Hill Gaol (elite_2). Built to the landmark rule
(docs/exploration/set_dressing_rules.md section 8): the hero fills the middle, the edge is closed, the fight is on and inside it.
Slots in tools/scenes/showcase_slots.json. Run: python tools/scenes/hill_rooms.py [name ...]
"""
import math
import sys

from field_rooms import WX, D, S, M, MS, Blocks, _raise, fit_faces

FACES = (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1))


def _room(name, kind, title, mood="noon"):
    m = S.Map(name, WX, "ruined_hill", kind, title, mood)
    s = m.s
    s.d = D
    s.exits = {"N1": M.side_cells(s, "N", 11), "S1": M.side_cells(s, "S", 11)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    return m, s


def _ground(h, skin, base, bank, edge_skin=Blocks.GRASS):
    """The room's floor at `base`, closed by a bank at `bank` on every edge but the gates (x 10-12) at N1 and S1."""
    for x in range(WX):
        for z in range(D):
            on_edge = x in (0, 22) or z in (0, 20)
            gate = 10 <= x <= 12 and z in (0, 1, 19, 20)
            h[(x, z)] = bank if on_edge and not gate else base
            skin[(x, z)] = Blocks.ROAD if gate else edge_skin


LIFT = 3


def _terrace(h, skin, extra, name, base, box):
    """Set the hero on its hill. Everything built is lifted by LIFT; the yard inside `box` (x0, z0, x1, z1) plus a margin stays at
    the lifted `base`, a broad terrace runs three lower round it, the foot of the hill six lower; the edge bank is low. Terrace edges
    shift in runs of five tiles, never per tile. The way N1-S1 (x 9-13) climbs from each gate in steps of 1. Returns the lifted extras."""
    for c in h:
        h[c] += LIFT
    base += LIFT
    x0, z0, x1, z1 = box
    def band(x, z):
        d = max((x0 - x, "w", z // 5), (x - x1, "e", z // 5), (z0 - z, "n", x // 5), (z - z1, "s", x // 5))
        d = d[0] - M.hsh(name, "tr", d[1], d[2]) % 2
        return 0 if d <= 1 else 1 if d <= 3 else 2
    for c in list(h):
        if h[c] == base and c[0] not in (0, 22) and c[1] not in (0, 20) and not (skin.get(c) == Blocks.ROAD and c[1] in (1, 19)):
            h[c] = base - (0, 3, 6)[band(*c)]
    terr = [c for c in h if h[c] < base and c[0] not in (0, 22) and c[1] not in (0, 20)]
    for _ in range(2):                                                                # no lone blocks on the terrace edges
        for c in terr:
            ns = [h.get((c[0] + dx, c[1] + dz)) for (dx, dz), _y in FACES]
            for v in set(ns):
                if v is not None and v != h[c] and v <= base and ns.count(v) >= 3:
                    h[c] = v
    for x in range(WX):
        for z in range(D):
            if x in (0, 22) or z in (0, 20) or (skin.get((x, z)) == Blocks.ROAD and z in (1, 19)):
                h[(x, z)] = base - 4                                         # the gates and the low bank
    for x in range(9, 14):
        for zs in (range(1, 11), range(19, 9, -1)):
            prev = h[(x, zs[0] - (1 if zs.step > 0 else -1))]
            for z in zs:
                if prev >= base:
                    break
                if h[(x, z)] <= base:
                    h[(x, z)] = prev + 1                                              # a broad ramp, five wide
                prev = h[(x, z)]
    return [(x, layer + LIFT, z, k) for x, layer, z, k in extra]


def _finish(m, s, b, h, skin, solid=(), arena=(11, 16), r=2, dress=None):
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        s.surfaces[c] = {Blocks.GRASS: "grass", Blocks.DRY: "dry", Blocks.ROAD: "dry", Blocks.WOOD: "dry"}.get(skin.get(c), "stone")
    if solid:
        MS.solid(s, sorted(solid))
    s.road |= {c for c, k in skin.items() if k == Blocks.ROAD}
    if dress:
        dress()
    m.finish(arena, arena_r=r, planting=False)


def _stonework(s, b, h, skin, name, walls, top=34):
    """Coursed stone and arrow slits on every wall face, broken mossy caps on the wall tops, moss streaks down the tall faces."""
    fit_faces(s, b, walls, lambda x, z, lo, k: ("c_tg_slit%d" if k >= 5 and (x * 3 + z) % 5 == 0 else "c_tg_face%d") % k, top=top)
    for c in sorted(walls):
        MS._at(s, "c_ab_cap%d" % (M.hsh(name, "cap", *c) % 4), c[0], c[1], h[c] + 1, M.hsh(name, "cy", *c) % 4)
        for (dx, dz), yaw in FACES:
            if h.get((c[0] + dx, c[1] + dz), 99) < h[c] - 5 and M.hsh(name, "wm", c[0], c[1], yaw) % 3 == 0:
                MS._at(s, "c_wf_wallmoss", c[0], c[1], h[c] + 1, yaw)


def _hillside(s, h, skin, name, base, keep_off=()):
    """The hill's slopes: dead and burnt trees and young ones on the terraces, never on the way or beside the gates."""
    trees = ("c_tree_dead", "c_bh_tree_s", "c_tree_young", "c_tree_dead", "c_tree_broad")
    for c in sorted(h):
        x, z = c
        if h[c] < base and skin.get(c) == Blocks.GRASS and not 8 <= x <= 14 and 1 <= x <= 21 and 1 <= z <= 19 and c not in keep_off:
            k = M.hsh(name, "tree", x, z)
            if k % 9 == 0 and c not in s.taken:
                MS._at(s, trees[k % len(trees)], x, z, h[c], k % 4)
                MS.solid(s, [c])
    S.scatter_cover(s, grass_share=0.4, stone_share=0.06)


def build_spire(name):
    """The Broken Spire (layout A, torn open south). The hill's great round watchtower, eleven tiles across, stands in the middle of a
    yard ringed by the old rampart; its south face is torn away down to a heap of rubble, so the camera sees the stair that climbs inside
    the thickness of its wall, round by the west and north, to the broken floor at 14 over the north half. The walls stand to 28.
    Fight tiers: the yard (4), the rampart (7), the rubble (5-8), the stair (5-13), the floor (14)."""
    m, s = _room(name, "battle", "The Broken Spire")
    YARD, BANK, FLOOR, WALL = 4, 7, 11, 28
    h, skin = {}, {}
    _ground(h, skin, YARD, BANK)
    cx, cz = 11, 9
    ring, inner = [], []
    for x in range(WX):
        for z in range(D):
            r = math.hypot(x - cx, z - cz)
            a = math.degrees(math.atan2(z - cz, x - cx)) % 360                     # 90 = south, 180 = west, 270 = north
            if r <= 3.3:
                h[(x, z)], skin[(x, z)] = YARD, Blocks.STONE                          # the tower's floor
            elif r <= 4.6:
                inner.append(((a - 135) % 360, (x, z)))
            elif r <= 5.8:
                ring.append((a, (x, z)))
    torn = lambda a: 40 <= a <= 140
    for a, c in ring:
        if torn(a):
            h[c], skin[c] = 5 + (M.hsh(name, "rb", *c) % 4), Blocks.STONE           # the fallen face, a heap of rubble
        else:
            h[c], skin[c] = WALL - (M.hsh(name, "wt", *c) % 6) * (2 if a < 200 or a > 340 else 1), Blocks.STONE
    inner.sort()
    stair = [c for k, c in inner if k <= 265]                                         # from the south-west, round by west and north
    for i, c in enumerate(stair):
        h[c], skin[c] = min(FLOOR - 1, 5 + i * (FLOOR - 6) // max(1, len(stair) - 1)), Blocks.WOOD
    for k, c in inner:
        if k > 265:
            a = (k + 135) % 360
            h[c], skin[c] = (5 + M.hsh(name, "ri", *c) % 3, Blocks.STONE) if torn(a) else (WALL - 4, Blocks.STONE)
    deck = [(x, z) for x in range(WX) for z in range(D) if math.hypot(x - cx, z - cz) <= 3.3 and z <= cz]
    extra = [(x, FLOOR, z, Blocks.WOOD) for x, z in deck]
    extra = _terrace(h, skin, extra, name, YARD, (5, 3, 17, 15))
    b = _raise(h, skin, extra)
    Y = YARD + LIFT

    def dress():
        walls = {c for c in h if skin.get(c) == Blocks.STONE and h[c] >= Y + 9}
        _stonework(s, b, h, skin, name, walls)
        for c in sorted(h):                                                           # the fallen face: rubble heaped where it came down
            if skin.get(c) == Blocks.STONE and Y < h[c] < Y + 9 and M.hsh(name, "rbl", *c) % 2 == 0:
                MS._at(s, "c_dam_rubble", c[0], c[1], h[c], M.hsh(name, "rb", *c) % 4)
        for c in ((9, 17), (14, 16), (7, 15)):                                        # blocks thrown clear into the yard
            MS._at(s, "c_dam_rubble", c[0], c[1], h[c], 1)
            MS.solid(s, [c])
        _hillside(s, h, skin, name, Y)
    _finish(m, s, b, h, skin, arena=(11, 16), dress=dress)


def build_hall(name):
    """The Burnt Hall (layout A, across). The lord's great hall, burnt with him in it: a stone footing nineteen tiles long across the
    room, its timber walls gone, the charred cruck frames still standing over the floor like ribs to 18. Doors mid both long sides take
    the way through it; the dais at the west end, the minstrels' gallery over the east end, the great hearth in the middle; a ringwork
    bank closes the yard. Fight tiers: the yard (3), the bank (6), the hall floor (5), the dais (7), the gallery (10)."""
    m, s = _room(name, "battle", "The Burnt Hall", "dusk")
    YARD, BANK, FLOOR, DAIS, GALL, FRAME = 3, 6, 5, 7, 10, 18
    h, skin = {}, {}
    _ground(h, skin, YARD, BANK)
    X0, X1, Z0, Z1 = 2, 20, 6, 14
    for x in range(X0, X1 + 1):
        for z in range(Z0, Z1 + 1):
            side = z in (Z0, Z1) or x in (X0, X1)
            door = z in (Z0, Z1) and 10 <= x <= 12
            if side and not door:
                h[(x, z)], skin[(x, z)] = FLOOR + 3 - (M.hsh(name, "fw", x, z) % 3 == 0), Blocks.STONE   # the footing wall, burnt down
            else:
                h[(x, z)], skin[(x, z)] = FLOOR, Blocks.WOOD
    for z in (Z0 - 1, Z1 + 1):
        for x in (10, 11, 12):
            h[(x, z)], skin[(x, z)] = FLOOR - 1, Blocks.STONE                         # the door steps
    for x in range(X0 + 1, 6):
        for z in range(Z0 + 1, Z1):
            h[(x, z)], skin[(x, z)] = DAIS, Blocks.STONE                              # the dais
    for z in (9, 10, 11):
        h[(6, z)] = FLOOR + 1                                                         # its step
    hearth = {(x, z) for x in (10, 11, 12) for z in (9, 10, 11)}
    for c in hearth:
        h[c], skin[c] = FLOOR + 1, Blocks.STONE
    gallery = [(x, z) for x in range(16, X1) for z in range(Z0 + 1, Z1)]
    for z, lv in ((7, 6), (8, 7), (9, 8), (10, 9)):                                   # the gallery stair up the east end
        h[(15, z)], skin[(15, z)] = lv, Blocks.WOOD
    for z in range(Z0 + 1, Z1):
        h[(16, z)] = GALL if z <= 10 else h[(16, z)]
    posts = [(x, z) for x in (4, 7, 14, 17) for z in (Z0, Z1)]
    extra = [(x, GALL, z, Blocks.WOOD) for x, z in gallery if not (x == 16 and z <= 10)]
    extra = _terrace(h, skin, extra, name, YARD, (2, 5, 20, 15))
    b = _raise(h, skin, extra)
    F = FLOOR + LIFT

    def dress():
        walls = {c for c in h if skin.get(c) == Blocks.STONE and h[c] >= F + 2 and X0 <= c[0] <= X1 and Z0 <= c[1] <= Z1}
        _stonework(s, b, h, skin, name, walls, top=20)
        for x, v in ((4, 0), (7, 1), (14, 2), (17, 0)):                               # the charred crucks over the hall
            MS._at(s, "c_hr_cruck%d" % v, x, 10, F, 0)
            MS.solid(s, [(x, 10)])
        for x, z, lv, v, yaw in ((4, 7, 7, 0, 0), (4, 10, 14, 0, 0), (4, 13, 7, 1, 0),        # purlins between the crucks, burnt through
                                 (7, 7, 7, 1, 0), (7, 10, 14, 1, 0), (14, 10, 14, 1, 2),   # over the hearth; none low over the gallery
                                 (14, 10, 14, 1, 0)):
            MS._at(s, "c_hr_purlin%d" % v, x, z, F + lv, yaw)
        MS._at(s, "c_f_hearth", 11, 10, F + 1, 2)
        MS._at(s, "c_tn_seat_burnt", 3, 10, DAIS + LIFT, 1)                           # the lord's burnt chair on the dais
        MS.solid(s, [(3, 10)])
        for (x, z), yaw in (((9, 8), 1), ((13, 12), 3), ((15, 12), 0)):                # roof beams that fell burning
            MS._at(s, "c_ab_beam", x, z, F, yaw)
            MS.solid(s, [(x, z)])
        for (x, z), yaw in (((8, 12), 0), ((12, 7), 2)):
            MS._at(s, "c_tn_seat_burnt", x, z, F, yaw)
        for c in sorted(h):
            if skin.get(c) == Blocks.WOOD and h[c] == F and M.hsh(name, "ash", *c) % 5 == 0 and c not in s.taken:
                k = M.hsh(name, "ak", *c)
                MS._at(s, "c_bh_ash_" + "abcd"[k % 4], c[0], c[1], F, k % 4)
        _hillside(s, h, skin, name, YARD + LIFT)
    _finish(m, s, b, h, skin, solid=hearth, arena=(8, 10), dress=dress)


def build_gaol(name):
    """The Hill Gaol (layout A, keep round the pit). The lord's prison: a square stone keep thirteen tiles across round a deep pit,
    the cells in two rings of galleries looking down into it, a walkway across the pit with the cage hung beside it, the warden's tower
    over the north-east corner; the keep's front has fallen, so the lower gallery opens on the yard and rubble climbs to the upper one.
    Fight tiers: the pit (0), the yard and the lower gallery (4), the upper gallery and the walkway (8), the wall walk (10), the warden's
    tower (14)."""
    m, s = _room(name, "elite", "The Hill Gaol", "dusk")
    PIT, YARD, UP, WALK, TOWER, BANK = 1, 4, 8, 10, 14, 7
    h, skin = {}, {}
    _ground(h, skin, YARD, BANK)
    X0, X1, Z0, Z1 = 5, 17, 4, 16
    cells = set()
    for x in range(X0, X1 + 1):
        for z in range(Z0, Z1 + 1):
            d = min(x - X0, X1 - x, z - Z0, Z1 - z)
            c = (x, z)
            if d >= 4:
                lv = {Z1 - 4: YARD - 1, Z1 - 5: YARD - 2}.get(z, PIT)                 # the pit, stepping down from the south
            elif d == 3:
                lv = YARD                                                             # the lower gallery round the pit's rim
            elif d == 2:
                lv = UP + 4 if (x + z) % 2 == 0 and z < Z1 - 1 else UP                 # the cells, with the upper gallery between
                if lv > UP:
                    cells.add(c)
            elif d == 1:
                lv = UP
            else:
                lv = WALK
            h[c], skin[c] = lv, Blocks.DRY if lv == PIT else Blocks.STONE
    for x in range(X0, X1 + 1):                                                       # the fallen front
        for z in (Z1 - 2, Z1 - 1, Z1):
            if 9 <= x <= 13:
                h[(x, z)] = YARD
            elif X0 + 1 <= x <= 8 or 14 <= x <= X1 - 1:
                h[(x, z)] = UP - (z - (Z1 - 2)) - (1 if x in (8, 14) else 0)          # rubble up to the upper gallery
    for x in list(range(X0 + 1, 9)) + list(range(14, X1)):                            # the rubble's toe in the yard
        h[(x, Z1 + 1)], skin[(x, Z1 + 1)] = YARD + 1, Blocks.STONE
    for c in ((X0, Z1), (X1, Z1)):
        h[c] = UP + 1
    for c in ((X0, Z1 - 1), (X1, Z1 - 1)):
        h[c] = WALK - 1 + 0
    for x in range(X1 - 3, X1 + 1):                                                   # the warden's tower: a roof off the wall walk,
        for z in range(Z0, Z0 + 4):                                                   # the turret standing over its back half
            h[(x, z)], skin[(x, z)] = (WALK + 1 if x < X1 - 1 else TOWER + 6), Blocks.STONE
    walkway = [(x, 10) for x in range(9, 14)]                                          # across the pit at the upper gallery
    extra = [(x, UP, z, Blocks.WOOD) for x, z in walkway]
    for x in range(X0, X1 + 1):                                                       # parapet stubs on the wall walk
        for z in (Z0,):
            if x % 2 == 0 and x < X1 - 3:
                extra.append((x, WALK + 1, z, Blocks.STONE))
    extra = _terrace(h, skin, extra, name, YARD, (5, 4, 17, 17))
    b = _raise(h, skin, extra)
    G, Y = UP + LIFT, YARD + LIFT

    def dress():
        walls = {c for c in h if skin.get(c) == Blocks.STONE and h[c] >= G + 2}
        _stonework(s, b, h, skin, name, walls)
        for c in sorted(cells):                                                       # a barred door in each cell, on its gallery side
            for (dx, dz), yaw in FACES:
                n = (c[0] + dx, c[1] + dz)
                if h.get(n) == G + LIFT - LIFT and n not in cells:
                    MS._at(s, "c_hg_door", c[0], c[1], G, yaw)
                    break
        MS._at(s, "c_hg_cage", 12, 10, G, 0)                                          # the cage hung out over the pit
        MS.solid(s, [(12, 10)])
        for c in ((X0, Z0), (X0, Z1 - 1), (X1, Z1 - 1)):
            MS._at(s, "c_brazier", c[0], c[1], h[c], 0)
        for c in sorted(h):
            if h[c] == PIT + LIFT and M.hsh(name, "bn", *c) % 4 == 0:
                MS._at(s, "c_dam_rubble", c[0], c[1], h[c], M.hsh(name, "rb", *c) % 4)
        _hillside(s, h, skin, name, Y)
    _finish(m, s, b, h, skin, solid=cells, arena=(11, 18), dress=dress)


BUILDERS = {"hill_1": build_spire, "hill_2": build_hall, "hill_3": build_gaol}

if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(BUILDERS)):
        BUILDERS[n](n)
