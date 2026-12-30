"""Cliff Terraces fight rooms remade as landmarks (owner, 2026-12-30: picked the ridge castle and the pass gate; layouts B and A):
cliff_1 The Ridge Castle (elite_1), cliff_2 The Pass Gate (elite_2). Built to the landmark rule (docs/exploration/set_dressing_rules.md
section 8): the room is the landmark. Slots in tools/scenes/showcase_slots.json.
Run: python tools/scenes/cliff_rooms.py [name ...]
"""
import math
import sys

from field_rooms import WX, D, S, M, MS, Blocks, _raise
from forest_rooms import _lad
from river_rooms import _masonry, _merlons, _rock, _plant, _clutter


def _room(name, kind, title, mood="noon"):
    m = S.Map(name, WX, "cliff_terraces", kind, title, mood)
    s = m.s
    s.d = D
    s.exits = {"N1": M.side_cells(s, "N", 11), "S1": M.side_cells(s, "S", 11)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    return m, s


def _finish(m, s, b, h, skin, solid=(), arena=(11, 10), r=2, dress=None):
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        s.surfaces[c] = {Blocks.GRASS: "grass", Blocks.DRY: "dry", Blocks.ROAD: "dry", Blocks.WOOD: "dry"}.get(skin.get(c), "stone")
    MS.solid(s, sorted(solid))
    s.road |= {c for c, k in skin.items() if k == Blocks.ROAD}
    if dress:
        dress()
    m.finish(arena, arena_r=r, planting=False)


def _set(h, skin, cells, lv, sk):
    for c in cells:
        if c in h:
            h[c], skin[c] = lv, sk


def _box(x0, z0, x1, z1):
    return [(x, z) for x in range(x0, x1 + 1) for z in range(z0, z1 + 1)]


def _disc(cx, cz, r):
    return [(x, z) for x in range(int(cx - r) - 1, int(cx + r) + 2) for z in range(int(cz - r) - 1, int(cz + r) + 2)
            if math.hypot(x - cx, z - cz) <= r]


def _vault(extra, cells, lo, hi):
    """Stone over a gate passage, from layer `lo` to `hi`."""
    extra += [(x, lv, z, Blocks.STONE) for x, z in cells for lv in range(lo, hi + 1)]


def _breach(h, skin, built, cells, lv):
    """Demolished: the masonry over `cells` has come down to a rubble heap at `lv`; returns the heap."""
    heap = [c for c in cells if c in h]
    _set(h, skin, heap, lv, Blocks.STONE)
    built -= set(heap)
    return set(heap)


def _wreckage(s, name, heap, loose, beams=()):
    """Rubble on the breaches, loose stones, timbers and smashed gear on the ground (`loose`: (cell, model))."""
    for c in sorted(heap):
        if c not in s.taken:
            MS._at(s, "c_dam_rubble", c[0], c[1], s.h[c], M.hsh(name, "rb", *c) % 4)
    for c, model in list(loose) + [(c, "c_ab_beam") for c in beams]:
        if c in s.taken or c in s.reserved:
            continue
        MS._at(s, model, c[0], c[1], s.h[c], M.hsh(name, "wk", *c) % 4)
        s.taken.add(c)


def _wreck(h, skin, name, cells, lo, spread):
    """Wreckage (owner 2026-12-30: "wreckage and demolish of the structure"): `cells` come down to a rubble heap `lo` to
    `lo + spread - 1` high, lumpy in two-tile clumps so it reads as fallen masonry and not as stairs."""
    for c in cells:
        h[c], skin[c] = lo + M.hsh(name, "wr", c[0] // 2, c[1] // 2) % spread, Blocks.STONE
    return set(cells)


def _jag(h, name, cells, drop):
    """A broken top: `cells` lose 0 to `drop` levels in two-tile clumps, the bitten crown of a slighted tower."""
    for c in cells:
        h[c] -= 2 * (M.hsh(name, "jg", c[0] // 2, c[1] // 2) % (drop // 2 + 1))
    return set(cells)


def _debris(s, h, rubble, name):
    """Rubble on every heap, with a fallen beam on some, and a spill of loose stones onto the ground beside it."""
    for c in sorted(rubble):
        if c in s.taken:
            continue
        k = M.hsh(name, "db", *c) % 5
        MS._at(s, "c_ab_beam" if k == 0 else "c_dam_rubble", c[0], c[1], h[c], M.hsh(name, "dy", *c) % 4)
        s.taken.add(c)


def _props(s, items, solid=True):
    """Story pieces: (cell, model, yaw); each on the ground of its cell, solid unless it hangs over a way."""
    for c, model, yaw in items:
        if c in s.taken or (solid and c in s.reserved):
            continue
        MS._at(s, model, c[0], c[1], s.h[c], yaw)
        if solid:
            MS.solid(s, [c])
        s.taken.add(c)


def build_ridge_castle(name):
    """The Ridge Castle (owner 2026-12-30, layout B; then "this looks like a road rather than a landmark" and layout A of the landmark
    redraw: "the castle fills the ridge"). The whole room is the castle on the ridge's crest: curtain walls run round the room's edge,
    sheer drops fall away outside at the north-west and south-east corners where the ridge narrows; the bailey in the middle is the
    arena, paved; a great keep in the south-west towers over it, broken open on the bailey's side so the fight climbs its floors; a
    tower stands on the north-east peak. S1 is the gatehouse, N1 a postern; no road crosses.
    Fight tiers: the bailey (8), the wall-walk (12), the keep's floors (13, 17)."""
    m, s = _room(name, "elite", "The Ridge Castle")
    BAILEY, WALK = 8, 12
    inside = {(x, z) for x in range(2, 20) for z in range(2, 19) if x + z >= 7 and (22 - x) + (20 - z) >= 11}
    h, skin = {}, {}
    for x in range(WX):
        for z in range(D):
            c = (x, z)
            if x + z < 5 or (22 - x) + (20 - z) < 9:
                h[c], skin[c] = 2, Blocks.GRASS                                                         # below the drops
            elif c in inside:
                h[c], skin[c] = BAILEY, Blocks.DRY                                                       # the bailey
            else:
                h[c], skin[c] = 6, Blocks.STONE                                                          # the ridge's rock outside the walls
    built = {c for c in inside if any((c[0] + dx, c[1] + dz) not in inside for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    _set(h, skin, built, WALK, Blocks.STONE)                                                             # the curtain round the edge
    keep = _box(1, 10, 8, 19)                                                                            # the great keep, south-west: only its
    for x, z in keep:                                                                                    # west and south walls stand, broken
        if x <= 2:                                                                                       # lower towards the bailey; its floors
            lv = 26                                                                                      # lie open to the east and north
        elif z >= 18:
            lv = 26 - 2 * (x - 2)
        elif z == 10 and x <= 4:
            lv = 20 - 2 * (x - 3)
        else:
            lv = 13
        h[(x, z)], skin[(x, z)] = lv, (Blocks.STONE if lv != 13 else Blocks.DRY)
    floor = [c for c in keep if h[c] == 13]
    built |= set(keep)
    tower = _disc(17.5, 4.0, 2.6)
    _set(h, skin, tower, 20, Blocks.STONE)                                                               # the north-east peak's tower
    built |= set(tower)
    gate_s, gate_n = _box(10, 17, 12, 20), _box(10, 0, 12, 3)
    _set(h, skin, _box(9, 17, 9, 20) + _box(13, 17, 13, 20), 18, Blocks.STONE)                            # the gatehouse's towers
    _set(h, skin, _box(9, 0, 9, 3) + _box(13, 0, 13, 3), 16, Blocks.STONE)                                # the postern's
    built |= set(_box(9, 17, 9, 20) + _box(13, 17, 13, 20) + _box(9, 0, 9, 3) + _box(13, 0, 13, 3))
    _set(h, skin, gate_s + gate_n, BAILEY, Blocks.DRY)
    built -= set(gate_s + gate_n) | set(floor)
    rubble = _wreck(h, skin, name, [c for c in built if c[0] <= 3 and 4 <= c[1] <= 8], BAILEY + 1, 3)       # the west curtain breached
    rubble |= _wreck(h, skin, name, [c for c in built if c[0] >= 17 and 11 <= c[1] <= 14], BAILEY + 1, 3)   # and the east
    rubble |= _wreck(h, skin, name, _box(13, 17, 13, 20), BAILEY + 2, 3)                                    # a gate tower thrown down
    rubble |= _wreck(h, skin, name, _box(9, 12, 10, 14) + [(11, 13)], BAILEY + 1, 2)                         # the keep's fall in the bailey
    built -= rubble
    jag = _jag(h, name, set(tower), 6) | _jag(h, name, [c for c in keep if h[c] >= 20], 6)                  # bitten crowns
    heap = _breach(h, skin, built, _disc(19.5, 12.5, 2.3), BAILEY + 1)                                   # the east curtain, breached
    heap |= _breach(h, skin, built, [c for c in tower if c[1] >= 5], 14)                                  # the tower's south half fell
    heap |= _breach(h, skin, built, _box(17, 7, 18, 8), BAILEY + 2)                                       # where it landed
    extra = []
    _vault(extra, _box(10, 18, 12, 20), BAILEY + 5, 18)
    _vault(extra, _box(10, 0, 12, 2), BAILEY + 5, 16)
    extra += [(x, 17, z, Blocks.WOOD) for x in range(3, 7) for z in range(12, 15)]                       # the keep's upper floor, timber
    b = _raise(h, skin, extra)

    def dress():
        _lad(s, "c_lad_8_13", (9, 15), BAILEY, (8, 15))                                                 # into the keep
        _lad(s, "c_lad_13_17", (5, 16), 13, (1005, 15))                                                 # up to its upper floor
        _lad(s, "c_lad_8_12", (15, 16), BAILEY, (15, 17))                                               # onto the wall-walk
        _lad(s, "c_lad_8_12", (5, 6), BAILEY, (4, 6))
        _masonry(s, b, built, name, caps=jag)
        _merlons(s, s.h, built - jag, {c for c in h if c not in built and c not in rubble}, name)
        _debris(s, s.h, rubble, name)
        _rock(s, s.h, {c for c in h if skin[c] == Blocks.STONE and c not in built and c not in rubble}, name)
        _clutter(s, s.h, {c for c in h if skin[c] == Blocks.DRY and c not in floor}, name, ("c_f_crates", "c_f_casks", "c_woodstack"), 14, solid=True,
                 keep_off=set(_disc(12, 9, 3.5)))
        _clutter(s, s.h, set(floor), name, ("c_q_blocks", "c_bh_hay"), 4)
        _plant(s, s.h, {c for c in h if skin[c] == Blocks.GRASS}, name, every=5)
        _props(s, (((15, 13), "c_well", 0), ((6, 6), "c_cart", 1), ((17, 10), "c_f_rack", 3), ((9, 16), "c_brazier", 0),
                   ((13, 16), "c_brazier", 0), ((5, 13), "c_brazier", 0), ((17, 4), "c_hk_banner", 2), ((1, 14), "c_hk_banner", 1),
                   ((9, 18), "c_hk_banner", 2), ((13, 18), "c_hk_banner", 2)))
        _wreckage(s, name, heap, (((16, 11), "c_dam_rubble"), ((14, 5), "c_dam_rubble"), ((8, 8), "c_wheel_broken"),
                                  ((6, 9), "c_dam_rubble"), ((15, 7), "c_vb_burnt")), beams=((16, 13), (13, 6), (10, 13)))
        _props(s, (((11, 19), "c_tg_portcullis", 0), ((11, 1), "c_tg_portcullis", 0)), solid=False)
    _finish(m, s, b, h, skin, arena=(12, 9), r=3, dress=dress)


def build_pass_gate(name):
    """The Pass Gate (owner 2026-12-30, layout A; then "this looks like a road rather than a landmark" and layout A of the landmark
    redraw: "the great gatehouse fills the gorge"). The whole room is the fortress that shuts the gorge between sheer cliffs: S1 is an
    outer gate into a walled killing yard, the arena; a great gatehouse fills the north half, its front broken open so the fight climbs
    a ledge and its floors; N1 runs through its passage beneath them. Timber galleries hang on both cliffs over the walls.
    Fight tiers: the yard (3), the walls and the ledge (8), the galleries (12), the gatehouse's floors (13, 17)."""
    m, s = _room(name, "elite", "The Pass Gate")
    YARD, WALK, LEDGE, FLOOR = 3, 8, 8, 13
    h, skin = {}, {}
    for x in range(WX):
        for z in range(D):
            c = (x, z)
            if x <= 2 or x >= 20:
                h[c], skin[c] = 24 - 2 * (abs(x - 11) - 9) - (2 if (z // 4) % 2 else 0), Blocks.STONE   # the cliffs, highest at the walls
            else:
                h[c], skin[c] = YARD, Blocks.DRY
    cliff = {c for c in h if skin[c] == Blocks.STONE}
    _set(h, skin, _box(1, 5, 2, 14), 12, Blocks.WOOD)                                                   # the galleries hung on the cliffs
    _set(h, skin, _box(20, 4, 21, 13), 12, Blocks.WOOD)
    walls = _box(3, 13, 3, 19) + _box(19, 13, 19, 19) + _box(4, 19, 18, 19)
    _set(h, skin, walls, WALK, Blocks.STONE)                                                             # the killing yard's walls
    _set(h, skin, _box(9, 19, 9, 20) + _box(13, 19, 13, 20), 15, Blocks.STONE)                            # the outer gate's towers
    _set(h, skin, _box(10, 19, 12, 20), YARD, Blocks.DRY)
    great = _box(3, 0, 19, 12)
    _set(h, skin, great, 22, Blocks.STONE)                                                               # the great gatehouse
    _set(h, skin, _box(6, 5, 16, 10), FLOOR, Blocks.DRY)                                                 # its floor, open to the south
    _set(h, skin, _box(6, 11, 16, 12), LEDGE, Blocks.STONE)                                              # the broken front, a ledge
    _set(h, skin, _box(10, 0, 12, 12), YARD, Blocks.DRY)                                                 # the passage N1 to the yard
    _set(h, skin, _box(9, 5, 9, 12) + _box(13, 5, 13, 12), FLOOR, Blocks.STONE)                           # its walls
    built = (set(walls) | set(great) | set(_box(9, 19, 9, 20) + _box(13, 19, 13, 20))) - {c for c in h if skin[c] == Blocks.DRY}
    heap = _breach(h, skin, built, _box(3, 15, 3, 17) + _box(4, 15, 4, 17), YARD + 2)                       # the yard's west wall, breached
    heap |= _breach(h, skin, built, _box(16, 0, 19, 3), 17)                                               # the gatehouse's corner fell in
    heap |= _breach(h, skin, built, _box(17, 4, 19, 5), 15)
    rubble = _wreck(h, skin, name, _box(16, 0, 19, 4), 9, 4)                                                # the gatehouse's NE corner fallen
    rubble |= _wreck(h, skin, name, _box(5, 19, 7, 19) + _box(3, 15, 3, 16), YARD + 1, 3)                   # the yard's walls breached
    rubble |= _wreck(h, skin, name, _box(14, 13, 16, 14), YARD + 1, 2)                                      # stone fallen off the front
    built -= rubble
    jag = _jag(h, name, [c for c in great if h[c] == 22], 6)                                                # the gatehouse's bitten crown
    extra = []
    _vault(extra, _box(10, 0, 12, 4), YARD + 5, 22)                                                      # the gatehouse's north arch
    extra += [(x, FLOOR, z, Blocks.STONE) for x in (9, 10, 11, 12, 13) for z in range(5, 11)]              # its floor over the passage
    extra += [(x, 17, z, Blocks.WOOD) for x in range(14, 17) for z in range(5, 8)]                        # an upper floor, timber
    _vault(extra, _box(10, 19, 12, 20), YARD + 5, 15)                                                    # the outer gate's arch
    b = _raise(h, skin, extra)

    def dress():
        _lad(s, "c_lad_3_8", (7, 13), YARD, (7, 12))                                                    # yard to the ledge
        _lad(s, "c_lad_3_8", (15, 13), YARD, (15, 12))
        _lad(s, "c_lad_8_13", (7, 11), LEDGE, (7, 10))                                                  # ledge to the floor
        _lad(s, "c_lad_13_17", (15, 8), FLOOR, (1015, 7))                                               # to the upper floor
        _lad(s, "c_lad_3_8", (4, 16), YARD, (3, 16))                                                    # yard to the walls
        _lad(s, "c_lad_3_8", (18, 16), YARD, (19, 16))
        _lad(s, "c_lad_8_12", (3, 13), WALK, (2, 13))                                                   # walls to the galleries
        _lad(s, "c_lad_8_12", (19, 13), WALK, (20, 13))
        _masonry(s, b, built, name, caps=jag)
        _merlons(s, s.h, built - jag, {c for c in h if c not in built and c not in cliff and c not in rubble}, name)
        _debris(s, s.h, rubble, name)
        _rock(s, s.h, cliff, name)
        for c in sorted(c for c in h if skin[c] == Blocks.WOOD):
            MS._at(s, "c_board", c[0], c[1], h[c], 0)
            for (dx, dz), yaw in (((1, 0), 1), ((-1, 0), 3)):
                if h.get((c[0] + dx, c[1] + dz), 99) < h[c] - 2:
                    MS._at(s, "c_fo_rail", c[0], c[1], h[c], yaw)
        for c, model, yaw in (((5, 17), "c_bf_shed", 1), ((17, 15), "c_wt_ashes", 0)):
            MS._at(s, model, c[0], c[1], h[c], yaw)
            MS.solid(s, [c])
        yard = {c for c in h if skin[c] == Blocks.DRY and h[c] == YARD and c[1] >= 13}
        _clutter(s, s.h, yard, name, ("c_f_crates", "c_f_casks", "c_f_sacks", "c_woodstack"), 7, solid=True, keep_off=set(_disc(11, 16, 2.5)))
        _props(s, (((7, 6), "c_gq_tent", 1), ((15, 9), "c_f_rack", 3), ((8, 15), "c_brazier", 0), ((14, 15), "c_brazier", 0),
                   ((5, 14), "c_cw_stakes", 1), ((17, 18), "c_cw_stakes", 3), ((4, 1), "c_hk_banner", 2), ((18, 1), "c_hk_banner", 2),
                   ((9, 20), "c_hk_banner", 2), ((13, 20), "c_hk_banner", 2)))
        _props(s, (((11, 19), "c_tg_portcullis", 0), ((11, 4), "c_tg_portcullis", 0)), solid=False)
        _wreckage(s, name, heap, (((6, 16), "c_dam_rubble"), ((16, 13), "c_dam_rubble"), ((13, 17), "c_wheel_broken"),
                                  ((8, 18), "c_dam_rubble"), ((16, 9), "c_vb_burnt")), beams=((7, 14), (12, 14), (8, 9)))
        _clutter(s, s.h, set(_box(6, 5, 8, 10) + _box(14, 8, 16, 10)), name, ("c_f_crates", "c_f_casks", "c_bh_hay"), 4)
    _finish(m, s, b, h, skin, arena=(11, 16), r=2, dress=dress)


BUILDERS = {"cliff_1": build_ridge_castle, "cliff_2": build_pass_gate}

if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(BUILDERS)):
        BUILDERS[n](n)
