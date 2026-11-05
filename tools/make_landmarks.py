#!/usr/bin/env python3
"""Set-piece prefabs too big for tools/make_prefabs.py's kinds. ruin_mountain_pass = the ELITE_PASS node (one overworld elite per island,
data/world/overworld_sites.gd ELITE_PASS_*), coloured by data/world/overworld_stamp.gd PASS_TONES (CLAY = the dark cave lining).
Run from the project root: python3 tools/make_landmarks.py
Same canvas, hash and checks as tools/make_prefabs.py (rows = z, north on top, columns = x, layer 0 = first voxel over the ground).
"""
from make_prefabs import Canvas, hsh, disc, OUT
import os

LANDMARK_PAL = {"R": "rock", "S": "stone", "W": "wood", "B": "bush", "A": "root", "P": "plank", "F": "fall", "O": "foam", "Q": "water", "C": "clay"}
DOOR = (6, 21)   # in front of the lower cave portal: the token stands there, the path comes in from the south


def ruin_mountain_pass():
    """Brief: data/world/prefabs/ruin_mountain_pass.txt. West terrace massif with dais, colonnade and stairs, a chasm, a rope bridge into a
    hollow east spire, and a waterfall out of the spire's south face into a stone plunge basin."""
    w, d = 28, 22
    c = Canvas("ruin_mountain_pass", w, d, LANDMARK_PAL, "S",
               "elite (ELITE_PASS), mountain pass: ruined terrace and colonnade, rope bridge, cavern spire with a waterfall")

    # --- west terrace massif (x 1..13): upper terrace top y8, mid ledge top y4, shoulder over the cave portal top y5 -------------
    for x in range(1, 14):
        for z in range(1, 19):
            r = hsh(x, z, 11)
            if z <= 9:
                h = 9
            elif z <= 12:
                h = 5
            elif x <= 7:
                h = 6
            elif x >= 12:
                h = 3 if r % 4 else 2      # chipped flank
            else:
                continue                   # lower grand stair below
            edge = x in (1, 13) or z in (1, 18) or (z == 9 and x >= 5) or (z == 12 and x >= 8)
            if edge and r % 5 == 0:
                h -= 1                     # jagged rim
            if (x, z) in ((1, 1), (13, 1), (1, 18)):
                continue
            c.column(x, z, -1, h - 1, "R")
            if h == 9 and z >= 2 and x >= 2 and r % 3 == 0:
                c.set(x, h - 1, z, "S")    # old paving showing through the rock
    # lower grand stair: x 8..11, rising north from z 18 (top y0) to the mid ledge at z 13 (top y4)
    for x in range(8, 12):
        for z in range(13, 19):
            top = min(18 - z, 4)
            c.column(x, z, -1, top, "S")
    for z in (14, 16):                     # chipped stair flanks (the treads stay whole on x 9..11)
        if hsh(8, z, 13) % 2:
            c.set(8, 18 - z, z, ".")
    # upper switchback stair: x 2..4, rising north from the mid ledge (top y4) to the terrace (top y8), turning onto z 9
    for x in range(2, 5):
        for z, top in ((12, 5), (11, 6), (10, 7)):
            c.column(x, z, -1, top, "S")
    for x in range(5, 8):
        c.set(x, 4, 12, "S")               # landing slab where the two flights meet

    # lower cave portal into the shoulder: x 4..7, z 16..18, opening 3 high, stone frame and lintel
    for z in range(16, 19):
        for x in range(4, 8):
            for y in range(0, 3):
                c.set(x, y, z, ".")
        c.column(3, z, 0, 3, "S")          # west jamb; the stair side wall is the east jamb
    for x in range(3, 9):
        c.set(x, 3, 18, "S")               # lintel
    for x in range(4, 8):
        c.set(x, -1, 19, "S")              # threshold slab
        c.set(x, 4, 19, "S")               # hood one row south of the face
    c.column(3, 19, 0, 4, "S")
    c.column(8, 19, 0, 4, "S")

    # circular dais on the terrace: centre (5.5, 4.5), r 3, one slab over the terrace
    for x, z in disc(5.5, 4.5, 3.0):
        if 2 <= x <= 12 and 2 <= z <= 9:
            c.set(x, 9, z, "S")
    for x, z in disc(5.5, 4.5, 1.2):
        c.set(x, 10, z, "S")               # altar step

    # retaining rim on the north and west terrace edges, broken 25%
    for x in range(2, 14):
        if hsh(x, 1, 21) % 4:
            c.column(x, 1, 9, 9 + hsh(x, 1, 22) % 3, "S")
    for z in range(2, 10):
        if hsh(1, z, 23) % 4:
            c.column(1, z, 9, 9 + hsh(1, z, 24) % 2, "S")

    # colonnade: three pier pairs along z at x 9 and x 12, broken lintels (35% kept)
    piers = [(9, 2, 8), (12, 2, 6), (9, 4, 8), (12, 4, 7), (9, 7, 6), (12, 7, 8)]
    for x, z, h in piers:
        c.column(x, z, 9, 9 + h - 1, "S")
    c.box(9, 2, 9, 4, 16, 16, "S")         # lintel west row, z 2..4
    c.box(10, 4, 11, 4, 15, 15, "S")       # arch across x at z 4 (stub, east pier too short)
    c.set(12, 16, 7, "S")
    c.set(12, 16, 6, "S")                  # broken lintel stub off the east pier
    c.set(10, 9, 5, "S")                   # fallen drums
    c.set(11, 9, 6, "S")
    c.set(11, 9, 3, "S")

    # --- east cavern spire (x 18..26, z 1..13), crest y20 off-centre at the north-east -----------------------------------------
    for x in range(18, 27):
        for z in range(1, 14):
            r = hsh(x, z, 31)
            dx, dz = (x - 24) / 4.0, (z - 4) / 5.0
            h = int(21 - 6 * min(1.0, (dx * dx + dz * dz) ** 0.5)) - r % 3
            if (x in (18, 26) or z in (1, 13)) and r % 4 == 0:
                h -= 2
            if (x, z) in ((18, 1), (26, 1), (18, 13), (26, 13)):
                h -= 4
            c.column(x, z, -1, h - 1, "R")
    # hollow chamber (floor top y7, open y8..15) with a mouth on the west face where the bridge lands
    for x in range(20, 25):
        for z in range(3, 12):
            for y in range(8, 16):
                c.set(x, y, z, ".")
    for x in (18, 19):
        for z in range(6, 11):
            for y in range(8, 12):
                c.set(x, y, z, ".")
    for z in (6, 10):
        c.set(18, 11, z, "R")              # rounded mouth corners
    # cracks through the shell
    for x, y, z in ((26, 10, 6), (26, 11, 6), (22, 12, 1), (25, 9, 13), (18, 14, 4)):
        c.set(x, y, z, ".")
    # spring on the chamber floor running south to an aperture in the south face
    for x, z in ((22, 5), (23, 5), (22, 6), (22, 7), (22, 8), (22, 9), (22, 10), (22, 11)):
        c.set(x, 7, z, "Q")
    for x in range(21, 24):
        for z in (12, 13):
            for y in range(8, 11):
                c.set(x, y, z, ".")
        c.set(x, 7, 12, "Q")
        c.set(x, 7, 13, "Q")

    # waterfall down the south face (z 14) into the plunge basin; foam where it lands
    for x in range(21, 24):
        for y in range(1, 8):
            c.set(x, y, 14, "F")
        c.set(x, 0, 14, "O")
    for x, z in disc(22.5, 17.0, 3.2):
        c.set(x, -1, z, "S")               # basin rim and floor
    for x, z in disc(22.5, 17.0, 2.4):
        c.set(x, -1, z, "Q")
    for x, z in disc(22.5, 17.0, 3.2):
        if (x, z) not in disc(22.5, 17.0, 2.4) and z >= 15:
            c.set(x, 0, z, "S")            # stepped rim course above the water
    for x in range(21, 24):
        c.set(x, 0, 15, "O")
        c.set(x, -1, 14, "Q")

    # --- suspension bridge x 14..17 over the chasm, deck sags from the terrace edge (top y8) to the cave floor (top y7) ----------
    for x, y in ((14, 8), (15, 7), (16, 7), (17, 7)):
        for z in range(7, 10):
            c.set(x, y, z, "P")
    for x, z in ((13, 7), (13, 9), (18, 7), (18, 9)):
        top = 11 if x == 13 else 10
        base = 9 if x == 13 else 8
        c.column(x, z, base, top, "W")     # anchor posts
    for x in (14, 17):
        c.set(x, 9 if x == 14 else 8, 7, "W")
        c.set(x, 9 if x == 14 else 8, 9, "W")
    c.set(18, 7, 7, "R")
    c.set(18, 7, 9, "R")

    # --- life and decor ----------------------------------------------------------------------------------------------------
    def top_of(x, z):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        return max(ys) if ys else -1

    for x, z in ((1, 19), (2, 20), (26, 19), (14, 18), (0, 15), (17, 12)):
        c.set(x, top_of(x, z) + 1, z, "B")
    for x, z in ((18, 4), (18, 12), (21, 1), (7, 15), (13, 3)):
        t = top_of(x, z)
        for y in range(max(t - 4, 0), t):
            if c.get(x, y, z) == "R" and (x in (18, 26) or z in (1, 13) or x == 13 or z == 15):
                c.set(x, y, z, "A")        # ivy on the cliff faces
    for x, z in ((3, 6), (1, 14), (14, 13), (16, 15), (19, 15)):
        y0 = top_of(x, z) + 1
        h = 3 + hsh(x, z, 41) % 2
        c.column(x, z, y0, y0 + h - 1, "W")
        c.set(x + (1 if hsh(x, z, 42) % 2 else -1), y0 + h - 1, z, "W")   # bare branch

    # cave lining: rock that faces the hollow chamber, its mouth, the waterfall aperture or the lower portal turns dark (CLAY)
    hollows = [(range(20, 25), range(3, 12), range(8, 16)), (range(18, 20), range(6, 11), range(8, 12)),
               (range(21, 24), range(12, 14), range(8, 11)), (range(4, 8), range(16, 19), range(0, 3))]
    for xs, zs, ys in hollows:
        for x in xs:
            for z in zs:
                for y in ys:
                    if c.get(x, y, z) is not None:
                        continue
                    for dx, dy, dz in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)):
                        if c.get(x + dx, y + dy, z + dz) == "R":
                            c.set(x + dx, y + dy, z + dz, "C")

    c.prune()
    for y in (1, 2):
        assert c.get(DOOR[0], y, DOOR[1]) is None, "door blocked"
    c.save()
    _set_door(c, DOOR)


def _set_door(c, door):
    """Writes the door line (Canvas.text has none) and this script's name into the saved file."""
    path = os.path.join(OUT, c.name + ".txt")
    with open(path) as f:
        text = f.read()
    text = text.replace("tools/make_prefabs.py", "tools/make_landmarks.py", 1)
    text = text.replace("entrance: S\n", "entrance: S\ndoor: %d,%d\n" % door, 1)
    with open(path, "w", newline="\n") as f:
        f.write(text)


def scenery_cave_gate():
    """Brief: carved cave gate massif. Off-centre jagged spire over a cave, a carved stone arch with beast-head corbels, steps that go up to the
    threshold and down into the dark cave floor, bushes on the west shelf, roots at the base. ELITE_CAVE node (one overworld elite per island)."""
    w, d = 16, 14
    door = (8, 13)
    c = Canvas("scenery_cave_gate", w, d, LANDMARK_PAL, "S",
               "elite (ELITE_CAVE), carved cave gate massif: jagged spire, beast-head arch, steps down into the cave")
    rows = {   # massif extent per row z: list of (x0, x1)
        0: [(4, 11)], 1: [(2, 13)], 2: [(1, 14)], 3: [(1, 14)],
        4: [(1, 14)], 5: [(1, 14)], 6: [(2, 14)], 7: [(2, 14)], 8: [(2, 14)],
        9: [(2, 4), (11, 14)], 10: [(2, 4), (11, 14)],
    }
    peak = (6.0, 3.0)   # tallest point off-centre, north-west of the gate
    for z, spans in rows.items():
        for x0, x1 in spans:
            for x in range(x0, x1 + 1):
                r = hsh(x, z, 81)
                dist = ((x - peak[0]) ** 2 + (z - peak[1]) ** 2) ** 0.5
                h = round(19 - 1.7 * dist) - r % 2
                if x <= 5 and z >= 4:
                    h = min(h, 10 - max(z - 6, 0))       # western flank, stepped down to the south
                elif x >= 10 and z >= 4:
                    h = min(max(h, 12 - max(z - 5, 0) * 2), 12)   # eastern flank
                if x in (x0, x1) and r % 4 == 0:
                    h -= 2                                # jagged edge
                h = max(h, 3)
                c.column(x, z, -1, h - 1, "R")
    # cave: hollow x 6..9 from the gate back to z 4, open y 0..4; the floor is the dark layer -1 (steps down from the threshold)
    for x in range(6, 10):
        for z in range(4, 11):
            c.column(x, z, 0, 4, ".")
            c.set(x, -1, z, "C")
        c.set(x, -1, 9, "S")                              # first step down, just inside the arch
        c.set(x, 0, 11, "S")                              # threshold step up from the approach
        c.set(x, -1, 11, "S")
        c.set(x, -1, 12, "S")                             # worn paving in front
    for z in range(4, 9, 2):
        c.set(6 + hsh(z, 1, 82) % 4, -1, z, "S")          # old cracked treads in the dark
    # arch gate: jambs x 5 and x 10, lintel y 5..6 over z 9..10, decorative lip on z 11, beast-head corbels on top of the jambs
    for z in (9, 10):
        c.column(5, z, -1, 4, "S")
        c.column(10, z, -1, 4, "S")
        for x in range(5, 11):
            c.column(x, z, 5, 6, "S")
    for x in range(6, 10):
        c.set(x, 6, 11, "S")
    for x in (5, 10):
        c.column(x, 11, 0, 6, "S")                        # carved heads, top y 6, jutting over the approach
        c.set(x, 7, 10, "S")
    c.set(9, 6, 11, ".")                                  # chipped lip
    c.set(10, 6, 10, ".")
    # fissures down the rock faces
    for x, z, ys in ((1, 3, range(3, 7)), (14, 4, range(2, 8)), (8, 0, range(4, 9)), (12, 1, range(5, 9))):
        for y in ys:
            c.set(x, y, z, ".")
    # cave lining: rock facing the hollow turns dark
    for x in range(6, 10):
        for z in range(4, 11):
            for y in range(0, 5):
                for dx, dy, dz in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, 0, -1)):
                    if c.get(x + dx, y + dy, z + dz) == "R":
                        c.set(x + dx, y + dy, z + dz, "C")

    def top_of(x, z):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        return max(ys) if ys else -1

    for x, z in ((3, 6), (4, 6), (3, 7)):
        c.set(x, top_of(x, z) + 1, z, "B")                # shelf foliage
    for x, z in ((0, 6), (0, 7), (1, 7)):
        c.column(x, z, 0, 1 if (x, z) != (1, 7) else 0, "B")
    for x, z in ((3, 12), (4, 13), (12, 12), (13, 13)):
        c.column(x, z, 0, hsh(x, z, 83) % 2, "W")         # roots bursting from the base (trunk wood)
    for x, z in ((2, 11), (13, 11)):
        c.column(x, z, 0, 1, "W")
    for x in (7, 8):
        for y in range(7, 10):
            if c.get(x, y, 10) == "R":
                c.set(x, y, 10, "A")                      # vines over the arch face
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def ruin_gothic_rotunda():
    """Brief: ruined gothic rotunda. Inner arcade ring (r 5) sheared to a jagged peak off-centre, gothic windows and ground arches; outer arcade
    ring (r 9) mostly collapsed; central stone basin with water; plank bridges from inner to outer ring on two intact pier pairs; broken rubble
    wall across the south. BATTLE_ROTUNDA node (one overworld battle per island)."""
    import math
    w = d = 24
    door = (12, 23)
    c = Canvas("ruin_gothic_rotunda", w, d, LANDMARK_PAL, "S",
               "battle (BATTLE_ROTUNDA), ruined gothic rotunda: arcade rings, central pool, plank bridges")
    cx = cz = 12.5   # disc() centres: cells 12 sit on the axis

    def polar(x, z):
        dx, dz = x + 0.5 - cx, z + 0.5 - cz
        return (dx * dx + dz * dz) ** 0.5, math.atan2(dz, dx)   # angle 0 = east, pi/2 = south (+z)

    for x, z in disc(cx, cz, 11.2):
        if 0 <= x < w and 0 <= z < d:
            c.set(x, -1, z, "S")                           # paved slab
    # central pool and basin rim
    for x, z in disc(cx, cz, 3.0):
        c.set(x, 0, z, "S")
    for x, z in disc(cx, cz, 2.0):
        c.set(x, 0, z, ".")
        c.set(x, -1, z, "Q")

    peak = -math.pi / 4   # north-east: tallest shard off-centre
    bridge_z = 12         # plank bridges run along z 12 (west and east)
    for x in range(w):
        for z in range(d):
            r, a = polar(x, z)
            # inner ring: gothic core
            if 4.4 <= r < 5.5:
                lean = max(0.0, math.cos(a - peak))
                h = int(7 + 12 * lean ** 3) - hsh(x, z, 91) % 3
                sector = int((a + math.pi) / (math.pi / 6))  # 12 sectors
                if hsh(sector, 0, 92) % 2 == 0 and lean < 0.6:
                    h = min(h, 3 + hsh(x, z, 93) % 3)        # sheared low (broken 50%)
                if z == bridge_z and x < 12 or z == bridge_z and x > 12:
                    h = max(h, 10)                           # bridge piers stay
                c.column(x, z, 0, h - 1, "S")
                f = (a + math.pi) / (math.pi / 4) % 1.0     # ground arch in the middle of every 45 degree bay
                if 0.3 < f < 0.7:
                    for y in range(0, 3):
                        c.set(x, y, z, ".")
                    if 0.4 < f < 0.6:
                        c.set(x, 3, z, ".")                  # pointed crown
                g = (a + math.pi) / (math.pi / 2) % 1.0     # gothic window, 4 high, in every 90 degree bay
                if 0.38 < g < 0.62 and h > 9:
                    for y in range(5, 9):
                        c.set(x, y, z, ".")
            # outer ring: arcade, 70% collapsed
            elif 8.4 <= r < 9.5:
                sector = int((a + math.pi) / (math.pi / 8))  # 16 sectors
                pier = abs(z - bridge_z) <= 0 and (x < 6 or x > 18)
                standing = pier or hsh(sector, 1, 94) % 10 < 3
                if standing:
                    h = 10 if pier else 9 - hsh(x, z, 95) % 2
                    c.column(x, z, 0, h - 1, "S")
                    f = (a + math.pi) / (math.pi / 8) % 1.0
                    if 0.25 < f < 0.75 and not pier:
                        for y in range(0, 5):
                            c.set(x, y, z, ".")              # arcade opening under the wall band
                else:
                    c.column(x, z, 0, hsh(x, z, 96) % 3 - 1, "S")   # rubble stub (none, 1 or 2)
    # south: clear way from the door through both rings to the pool
    for z in range(13, 24):
        for x in range(11, 15):
            for y in range(0, 6 if z > 18 else 4):
                if c.get(x, y, z) == "S" and not (z <= 15 and y == 0):
                    c.set(x, y, z, ".")
    # low broken rubble wall across the south, gap at the door
    for x in range(6, 19):
        if 11 <= x <= 14 or hsh(x, 22, 97) % 10 < 6:
            continue
        c.column(x, 22, 0, 1, "S")
    # plank bridges at y 9 between the ring piers (west x 4..7, east x 18..20), wood rails at the ends
    for xs in (range(4, 8), range(18, 21)):
        for x in xs:
            if c.get(x, 9, bridge_z) is None:
                c.set(x, 9, bridge_z, "P")
        for x in (xs[0], xs[-1]):
            c.set(x, 10, bridge_z, "W")
    for x, z in ((8, 8), (16, 16), (12, 6)):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        c.set(x, (max(ys) if ys else -1) + 1, z, "B")
    for x, z in ((5, 18), (19, 6), (3, 9)):
        c.set(x, 0, z, "B")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def ruin_arena_fortress():
    """Brief: ruined arena fortress. Tall open round tower (N, sliced open on its south-east face), a lower round tower with a door (W), a
    square keep with arched windows and a pyramid tile roof (NE), a grand broken arch between the north tower and the keep, a sunken arena of
    concentric rings, curved stairs up both flanks, rubble walls at the south. ELITE_FORT node (one overworld elite per island)."""
    import math
    w, d = 26, 24
    door = (13, 23)
    c = Canvas("ruin_arena_fortress", w, d, LANDMARK_PAL, "S",
               "elite (ELITE_FORT), ruined arena fortress: round towers, roofed keep, grand arch, sunken arena, curved stairs")
    pal = dict(LANDMARK_PAL)
    pal["R"] = "roof"     # this one needs roof tiles; its cliffs are not rock
    c.palette = pal
    c.box(0, 0, w - 1, d - 1, -1, -1, "S")                # full slab

    def round_tower(cx, cz, r, h, seed, shear=None, door_s=False):
        inner = [p for p in disc(cx, cz, r - 1.0)]
        for x, z in disc(cx, cz, r):
            if (x, z) in inner:
                continue
            top = h - 1
            dx, dz = x + 0.5 - cx, z + 0.5 - cz
            if shear and shear(dx, dz):
                top = 6 + hsh(x, z, seed) % 5             # sliced open
            c.column(x, z, 0, top, "S")
            if top == h - 1 and (x + z) % 2 == 0:
                c.set(x, h, z, "S")                       # crenels
            if abs(dx) < 0.8 and dz < 0 or abs(dz) < 0.8 and dx < 0:
                for y in range(5, top - 2, 5):
                    c.set(x, y, z, ".")                   # slit windows (north and west)
                    c.set(x, y + 1, z, ".")
        if door_s:
            x, z = int(cx), max(zz for xx, zz in disc(cx, cz, r) if xx == int(cx))
            c.column(x, z, 0, 1, ".")
            c.set(x, 2, z, "S")

    # north tower (tallest, sliced on its south-east face) and the western tower with a door
    round_tower(9.5, 3.5, 3.0, 22, 101, shear=lambda dx, dz: dx > 0.3 and dz > 0.3)
    round_tower(3.5, 7.5, 2.5, 16, 102, door_s=True)
    # square keep x 18..23, z 2..7, walls y 0..16, arched 2x2 windows on y 12, pyramid tile roof with overhang 1
    c.ring(18, 2, 23, 7, 0, 16, "S")
    for x, z in ((20, 2), (21, 2), (20, 7), (21, 7), (18, 4), (18, 5), (23, 4), (23, 5)):
        c.set(x, 12, z, ".")
        c.set(x, 13, z, ".")
    for x, z in ((20, 7), (21, 7)):
        c.column(x, z, 0, 2, ".")                         # keep door into the courtyard
        c.set(x, 3, z, "S")
    for i in range(4):
        c.ring(17 + i, 1 + i, 24 - i, 8 - i, 17 + i, 17 + i, "R")
    c.box(20, 4, 21, 5, 21, 21, "R")
    # grand arch x 12..17, z 3..5: piers x 12 and x 17, passage x 13..16 up to y 7, crumbled top
    for z in range(3, 6):
        c.column(12, z, 0, 11, "S")
        c.column(17, z, 0, 11, "S")
        for x in range(13, 17):
            top = 11 - (hsh(x, z, 103) % 3 if x in (14, 15) else 0)
            c.column(x, z, 8, top, "S")
        c.set(13, 8, z, ".")                              # rounded shoulders
        c.set(16, 8, z, ".")
    # sunken arena, centre (13.5, 13.5): rings step down to the floor on layer -1
    for x, z in disc(13.5, 13.5, 6.0):
        r = ((x + 0.5 - 13.5) ** 2 + (z + 0.5 - 13.5) ** 2) ** 0.5
        if r > 4.2:
            c.column(x, z, 0, 1, "S")
        elif r > 2.2:
            c.set(x, 0, z, "S")
    for x in range(12, 16):
        for z in range(17, 20):
            c.set(x, 1, z, ".")                           # south step down into the arena
    # curved stairs: east x 19..23 rising north from z 16 (top y0) to z 9 (top y7); west x 2..6 rising north from z 17 to z 12 (top y5)
    for z in range(9, 17):
        shift = round(1.5 * math.sin((16 - z) / 7.0 * math.pi))
        for x in range(19 - shift, 24 - shift):
            if (x in (19 - shift, 23 - shift)) and hsh(x, z, 104) % 4 == 0:
                continue                                  # broken edges
            c.column(x, z, 0, 16 - z, "S")
    for z in range(12, 18):
        shift = round(1.2 * math.sin((17 - z) / 5.0 * math.pi))
        for x in range(2 + shift, 7 + shift):
            if (x in (2 + shift, 6 + shift)) and hsh(x, z, 105) % 4 == 0:
                continue
            c.column(x, z, 0, 17 - z, "S")
    # ruined entrance flanks, height 3 broken 50%
    for x0, x1, z in ((5, 9, 20), (17, 21, 22)):
        for x in range(x0, x1 + 1):
            r = hsh(x, z, 106)
            if r % 2:
                c.column(x, z, 0, r % 3, "S")
    for x, z in ((8, 12), (18, 11), (5, 17), (2, 21)):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        c.set(x, (max(ys) if ys else -1) + 1, z, "B")
    for x, z in ((10, 5), (17, 7), (4, 9)):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z and c.v[p] == "S"]
        for y in ys:
            if 1 <= y <= 9:
                c.set(x, y, z, "A")                       # ivy
    for x, z in ((14, 20), (15, 21)):
        c.set(x, 0, z, "P")                               # dropped planks
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def ruin_courtyard_stairway():
    """Brief: ruined courtyard stairway. Paved courtyard (road slab) with rubble; on the east a raised curved balcony deck (top y5) on pillars,
    its tall curved outer wall (jagged, up to y11) with 2x3 arched windows; a curved stair inside the deck climbing from the south (ground) to
    the north (deck); broken wall fragments in the north-west (curved, with a ground arch) and south-west. BATTLE_STAIRS node."""
    import math
    w = d = 18
    door = (9, 17)
    c = Canvas("ruin_courtyard_stairway", w, d, dict(LANDMARK_PAL, T="road"), "S",
               "battle (BATTLE_STAIRS), ruined courtyard: curved stair up to an arched balcony, broken wall fragments")
    c.box(0, 0, w - 1, d - 1, -1, -1, "T")                 # paved courtyard
    gx, gz = 8.5, 8.5                                       # centre of the balcony curve

    def polar(x, z):
        dx, dz = x + 0.5 - gx, z + 0.5 - gz
        return (dx * dx + dz * dz) ** 0.5, math.degrees(math.atan2(dz, dx))   # 0 = east, +90 = south

    for x in range(w):
        for z in range(d):
            r, a = polar(x, z)
            if abs(a) > 100 or (a > 70 and r >= 5.6):
                continue                                    # west half stays courtyard; wall and deck stop short of the south approach
            if 8.0 <= r < 9.3:                              # outer balcony wall, jagged top, arched windows
                top = 11 - hsh(x, z, 111) % 3
                c.column(x, z, 0, top, "S")
                if int((a + 100) / 25) % 2 == 1 and top >= 10:
                    for y in range(7, 10):
                        c.set(x, y, z, ".")
            elif 5.6 <= r < 8.0:                            # deck slab
                c.set(x, 5, z, "S")
            elif 3.6 <= r < 5.6:                            # curved stair: ground at the south, deck height at the north
                top = max(0, min(5, round(5 * (90 - a) / 170)))
                c.column(x, z, 0, top, "S")
    for x, z in ((14, 9), (15, 6), (13, 3), (11, 2), (14, 12), (12, 14)):
        if polar(x, z)[0] >= 5.6:
            c.column(x, z, 0, 4, "S")                       # deck pillars
    # NW wall fragment: curved, centre (3, 3) r 4, crenels, one 2x3 ground arch, broken 30%
    for x in range(0, 9):
        for z in range(0, 9):
            dx, dz = x + 0.5 - 3.5, z + 0.5 - 3.5
            r = (dx * dx + dz * dz) ** 0.5
            if 3.4 <= r < 4.4 and not (dx > 0 and dz > 0):
                if hsh(x, z, 112) % 10 < 3:
                    c.column(x, z, 0, hsh(x, z, 113) % 2, "S")
                    continue
                c.column(x, z, 0, 5, "S")
                if (x + z) % 2 == 0:
                    c.set(x, 6, z, "S")
    for x in (2, 3):
        for y in range(0, 3):
            c.set(x, y, 0, ".")                             # ground arch (north side)
    # SW wall fragment x 1..6, z 11..13, broken 50%, with a gate remnant
    for x in range(1, 7):
        for z in (11, 12):
            if (x + z) % 2 == 0 or hsh(x, z, 114) % 2:
                h = 4 if x in (1, 4) else 1 + hsh(x, z, 115) % 3
                c.column(x, z, 0, h, "S")
    c.set(2, 4, 11, "S")
    c.set(3, 4, 11, "S")                                    # gate lintel stub
    # rubble on the paving, kept off the door lane
    for x, z in ((6, 4), (7, 10), (3, 15), (12, 16), (5, 8), (16, 15)):
        if c.get(x, 0, z) is None:
            c.set(x, 0, z, "S")
    for x, z in ((2, 9), (4, 15), (16, 12), (10, 5)):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        c.set(x, (max(ys) if ys else -1) + 1, z, "B")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def ruin_overgrown_temple():
    """Brief: overgrown temple ruin. Rectangular walled court on a raised floor (one step up from the ground) with holes and rubble, crumbling
    walls tallest at the rear, a rear dais swallowed by a gnarled root tree with a bush canopy, broken pillars, a broken south gate over the
    entrance steps. BATTLE_TEMPLE node (one overworld battle per island)."""
    w = d = 16
    door = (8, 15)
    c = Canvas("ruin_overgrown_temple", w, d, LANDMARK_PAL, "S",
               "battle (BATTLE_TEMPLE), overgrown temple ruin: root tree on the rear dais, crumbling walls, broken gate")
    c.box(1, 1, 14, 12, -1, -1, "S")                       # foundation slab
    c.box(6, 13, 9, 14, -1, -1, "S")
    for x in range(2, 14):                                  # raised court floor, sections gone to holes and rubble
        for z in range(2, 12):
            r = hsh(x, z, 121) % 10
            if r == 0:
                continue                                    # hole down to the slab
            c.set(x, 0, z, "S")
            if r == 1:
                c.set(x, 1, z, "S")                         # rubble
    # perimeter walls: north tallest, sides crumble toward the south, jagged tops
    for x in range(1, 15):
        c.column(x, 1, 0, 7 + hsh(x, 1, 122) % 3 - (2 if hsh(x, 1, 123) % 5 == 0 else 0), "S")
    for z in range(2, 13):
        for x in (1, 14):
            top = max(0, 7 - (z - 1) * 6 // 11 - hsh(x, z, 124) % 3)
            c.column(x, z, 0, top, "S")
    for x in list(range(1, 6)) + list(range(10, 15)):
        c.column(x, 12, 0, 1 + hsh(x, 12, 125) % 3, "S")
    # rear dais x 5..10, z 2..5, top y 2, a step down at z 6
    c.box(5, 2, 10, 5, 0, 2, "S")
    c.box(6, 6, 9, 6, 0, 1, "S")
    # south gate: jambs x 6 and x 9 over z 11..12 (lintel gone, east jamb broken lower), entrance steps z 13
    for z in (11, 12):
        c.column(6, z, 0, 5, "S")
        c.column(9, z, 0, 3, "S")
        for x in (7, 8):
            c.set(x, 0, z, "S")
            c.set(x, 1, z, ".")
    c.set(6, 6, 11, "S")                                    # lintel stub on the west jamb
    for x in range(6, 10):
        c.set(x, 0, 13, "S")                                # step up into the gate
    # pillars, tops 3..5 above the floor
    for x, z, h in ((3, 6, 5), (12, 6, 3), (3, 9, 4), (11, 8, 5), (5, 10, 2), (5, 6, 3)):
        c.column(x, z, 0, h, "S")
    # root tree on the dais: trunk, branches and roots in trunk wood (W), ivy (A) over the north wall, bush canopy up to y 10
    c.box(7, 3, 8, 4, 3, 8, "W")
    for (x, z), y in (((6, 3), 6), ((9, 4), 7), ((7, 2), 7), ((8, 5), 6), ((5, 3), 7), ((10, 4), 6), ((6, 2), 8), ((9, 2), 8)):
        c.set(x, y, z, "W")
    for x, z, y in ((5, 2, 3), (4, 3, 2), (3, 4, 1), (10, 2, 3), (11, 3, 2), (12, 4, 1), (7, 6, 2), (8, 6, 2), (6, 5, 3), (9, 5, 3)):
        c.set(x, y, z, "W")                                 # roots spilling off the dais
    for x, z in ((2, 2), (2, 3), (3, 2), (13, 2), (13, 3), (12, 2), (4, 4), (11, 5)):
        c.set(x, 1, z, "W")
    for x in (3, 4, 7, 8, 11, 12):
        top = max(p[1] for p in c.v if p[0] == x and p[2] == 1)
        for y in range(max(top - 3, 1), top + 1):
            c.set(x, y, 1, "A")                             # ivy draped over the rear wall
    for x, z in disc(7.5, 3.5, 3.6):
        if 1 <= z <= 6 and 3 <= x <= 12:
            c.set(x, 9, z, "B")                             # canopy
    for x, z in disc(7.5, 3.5, 2.2):
        c.set(x, 10, z, "B")
    for x, z in ((2, 10), (13, 10), (2, 2), (13, 7), (4, 11), (12, 11)):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        c.set(x, (max(ys) if ys else -1) + 1, z, "B")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def scenery_hollow_trunk():
    """Brief: overgrown hollow trunk. A huge fallen log running north-south forms a tunnel (x 7..11, open 4 high in the middle), splintered at
    both ends, its back covered in moss and flowering bushes; a slender living tree with a flat canopy on the west; a snapped dead trunk
    rising off the east flank to y 16; stones and roots at the base. BATTLE_TRUNK node (one overworld battle per island)."""
    w, d = 18, 14
    door = (9, 13)
    c = Canvas("scenery_hollow_trunk", w, d, LANDMARK_PAL, "S",
               "battle (BATTLE_TRUNK), overgrown hollow trunk: log tunnel, living tree, snapped dead trunk")
    for x in range(w):
        for z in range(d):
            c.set(x, -1, z, "B" if hsh(x, z, 131) % 3 == 0 else "S")   # stone and moss slab
    # log shell: half-cylinder around the axis x 9.5 at ground level, outer r 5.4, hollow r 3.6, z 2..12
    ax = 9.5
    for z in range(2, 13):
        end = z in (2, 12)
        for x in range(3, 16):
            dx = abs(x + 0.5 - ax)
            if dx > 5.4:
                continue
            top = int((5.4 ** 2 - dx * dx) ** 0.5)
            hollow = int((3.6 ** 2 - dx * dx) ** 0.5) if dx < 3.6 else -1
            if end and hsh(x, z, 132) % 3 == 0:
                top -= 1 + hsh(x, z, 133) % 2           # splintered ends
            for y in range(hollow + 1, top + 1):
                c.set(x, y, z, "W")
            if not end and 6 <= x <= 14 and 4 <= z <= 9 or not end and hsh(x, z, 134) % 3 == 0:
                c.set(x, top + 1, z, "B")               # moss over the back
                if hsh(x, z, 135) % 4 == 0:
                    c.set(x, top + 2, z, "B")           # flowering clumps
    # living tree on the west: slender trunk, two branches, flat wide canopy y 10..11, crown bump y 12
    c.column(2, 7, 0, 9, "W")
    c.set(3, 7, 7, "W")
    c.set(1, 8, 6, "W")
    for x, z in disc(2.5, 7.5, 3.0):
        if 0 <= x < w and 0 <= z < d:
            c.set(x, 10, z, "B")
    for x, z in disc(2.5, 7.5, 2.0):
        c.set(x, 11, z, "B")
    c.set(2, 12, 7, "B")
    c.set(2, 12, 8, "B")
    # dead trunk off the east flank, centre (13.5, 5.5): 2x2 to y 11, one column to the snapped tip at y 15, dead branches
    c.box(13, 5, 14, 6, 0, 11, "W")
    c.column(13, 5, 12, 15, "W")
    c.column(14, 6, 12, 13, "W")
    c.set(15, 9, 5, "W")
    c.set(16, 10, 5, "W")
    c.set(12, 13, 5, "W")
    # roots and vines: base of the dead trunk, roots by the stones, vines over the south mouth of the tunnel
    for x, z in ((15, 4), (15, 6), (14, 4), (13, 7), (12, 6)):
        c.set(x, 0, z, "W")                              # roots in trunk wood
    for x in (7, 11):
        for y in (3, 4):
            if c.get(x, y, 12) == "W":
                c.set(x, y, 12, "A")
    for x, y in ((8, 4), (10, 4)):
        c.set(x, y, 12, "A")                             # vine tips hanging into the mouth
    # ground stones framing the entrance and the west
    for x, z, h in ((4, 0, 1), (5, 0, 0), (1, 1, 1), (1, 2, 0), (5, 12, 1), (6, 13, 0), (13, 12, 1), (14, 13, 0), (16, 11, 0)):
        c.column(x, z, 0, h, "S")
    c.set(5, 0, 9, "W")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def scenery_cliff_cave():
    """Brief: cliff cave cove. Stepped rock ledges (island cliff strata, grass tops) wrap a cove: west cliff to y 9, east cliff to y 13, back
    wall to y 11 with a rock overhang from y 6 over the cave mouth and a dark recess cut into it; a shallow pool across the south with
    submerged stones and dead logs; ferns and small pines on the ledges. BATTLE_CLIFF node (one overworld battle per island)."""
    w, d = 20, 16
    door = (10, 15)
    c = Canvas("scenery_cliff_cave", w, d, LANDMARK_PAL, "S",
               "battle (BATTLE_CLIFF), cliff cave cove: stepped rock ledges, dark cave under an overhang, pool with dead logs")
    plan = [
        "RRRRRRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRRRRRR",
        "RRRRR........RRRRRRR",
        "RRRRR........RRRRRRR",
        "RRRR..........RRRRRR",
        "RRR............RRRRR",
        "RRR............RRRRR",
        "RR..............RRRR",
        "RR..QQ......QQ...RRR",
        "R..QQQQ....QQQQ..RRR",
        "..QQQQQQ..QQQQQQ..RR",
        "..QQQQQQ..QQQQQQ..RR",
        ".QQQQQQQQQQQQQQQQ..R",
        ".QQQQQQQQQQQQQQQQ..R",
    ]
    rock = {(x, z) for z, row in enumerate(plan) for x, ch in enumerate(row) if ch == "R"}

    def edge_dist(x, z):
        best = 9
        for zz, row in enumerate(plan):
            for xx, ch in enumerate(row):
                if ch != "R":
                    best = min(best, max(abs(xx - x), abs(zz - z)))
        return best

    for z, row in enumerate(plan):
        for x, ch in enumerate(row):
            if ch == "Q":
                c.set(x, -1, z, "Q")
            elif ch == ".":
                c.set(x, -1, z, "S")
            else:
                cap = 10 if x <= 5 else 14 if x >= 14 else 12   # west, east, back wall
                h = min(cap, 3 + 3 * edge_dist(x, z) - hsh(x, z, 141) % 2)   # ledges step up away from the cove
                if z <= 3 and 4 <= x <= 14 or z <= 6 and x in (3, 4, 13, 14):
                    h = max(h, cap - 1 - hsh(x, z, 143) % 2)   # back wall and mouth sides carry the overhang
                c.column(x, z, -1, h - 1, "R")
    # cave: rock overhang from y 6 over the inner cove (z 4..6), a recess cut into the back wall (x 7..12, z 1..3, y 0..5)
    for z in range(4, 7):
        for x in range(5, 14):
            if (x, z) not in rock:
                top = 8 + (2 if z == 4 else 1 if z == 5 else 0) - hsh(x, z, 142) % 2
                c.column(x, z, 6, top, "R")
    for x in range(7, 13):
        for z in range(1, 4):
            if z >= 3 or 8 <= x <= 11:
                c.column(x, z, 0, 5 - (1 if z == 1 else 0), ".")
    for x in range(5, 14):
        for z in range(0, 7):
            for y in range(0, 6):
                if c.get(x, y, z) is not None:
                    continue
                for dx, dy, dz in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, 0, -1), (0, -1, 0)):
                    p = (x + dx, y + dy, z + dz)
                    if c.v.get(p) in ("R", "S") and (p[1] >= 0 or (x, z) in rock or z <= 6):
                        c.set(*p, "C")              # dark cave lining (and its floor)
    # pool: submerged stones, dead logs half in the water
    for x, z in ((6, 13), (12, 12), (14, 14), (3, 14)):
        c.set(x, 0, z, "S")
    for x, z in ((4, 12), (5, 13), (15, 14), (8, 11)):
        c.set(x, 0, z, "W")
    c.set(6, 0, 12, "W")
    c.set(16, 0, 14, "W")
    c.set(9, 0, 11, "W")

    def top_of(x, z):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        return max(ys) if ys else -1

    for x, z in ((2, 8), (18, 9), (4, 6), (15, 8), (1, 10)):
        c.set(x, top_of(x, z) + 1, z, "B")          # ferns and moss on the ledges
    for x, z in ((3, 2), (16, 4), (18, 1)):        # small pines: trunk, three-tier cone
        y0 = top_of(x, z) + 1
        c.column(x, z, y0, y0 + 1, "W")
        for i, rr in enumerate((1.6, 1.1, 0.5)):
            for px, pz in disc(x + 0.5, z + 0.5, rr):
                if 0 <= px < w and 0 <= pz < d and c.get(px, y0 + 2 + i, pz) is None:
                    c.set(px, y0 + 2 + i, pz, "B")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def ruin_overhang_arch():
    """Brief: rock overhang with a ruined gothic arch. A C-shaped rock mass (cliff strata, grass top at y 5) closes over a dark cave whose
    mouth opens south; a lone gothic arch wall stands on the east of the plateau (y 6..13, top and east edge broken); steps climb the west
    flank to the plateau; trees, moss and roots on the flanks and the overhang edge. BATTLE_ARCH node (one overworld battle per island)."""
    w, d = 16, 14
    door = (8, 13)
    c = Canvas("ruin_overhang_arch", w, d, LANDMARK_PAL, "S",
               "battle (BATTLE_ARCH), rock overhang over a dark cave, lone ruined gothic arch on top")
    plan = [
        "....RRRRRRRR....",
        "...RRRRRRRRRR...",
        "..RRRRRRRRRRR...",
        ".RRRRRRRRRRRRR..",
        ".RRRRRRRRRRRRR..",
        ".RRRRR....RRRR..",
        ".RRR........RR..",
        "..RR........RR..",
        "...RR......RRR..",
        "....RRRRRRRR....",
        ".....RRRRRR.....",
        "......RRRR......",
        ".......RR.......",
        "................",
    ]
    for z, row in enumerate(plan):
        for x, ch in enumerate(row):
            if ch == "R":
                edge = any(not (0 <= x + dx < w and 0 <= z + dz < d) or plan[z + dz][x + dx] != "R"
                           for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                top = 5 - (1 + hsh(x, z, 151) % 2 if edge and hsh(x, z, 152) % 3 == 0 else 0)
                if z >= 10:
                    top = min(top, 14 - z)                     # snout steps down to the south
                c.column(x, z, -1, top, "R")
            else:
                c.set(x, -1, z, "S")                           # cave floor and ground slab
    # overhang: the hollow inside the C is roofed at y 4..5
    for z in range(5, 9):
        for x in range(2, 13):
            if plan[z][x] == ".":
                c.column(x, z, 4, 5, "R")
    # cave mouth through the snout: x 6..9, y 0..3, from the hollow out to the south
    for z in range(9, 13):
        for x in range(6, 10):
            for y in range(0, 4 if z < 12 else 3):
                c.set(x, y, z, ".")
    # dark lining on the rock around the cave
    for z in range(5, 13):
        for x in range(2, 13):
            for y in range(0, 4):
                if c.get(x, y, z) is not None:
                    continue
                for dx, dy, dz in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, 0, -1), (0, 0, 1), (0, -1, 0)):
                    p = (x + dx, y + dy, z + dz)
                    if c.v.get(p) in ("R", "S") and (dz != 1 or z + 1 < 13):
                        c.set(*p, "C")
    # gothic arch wall x 9..13, z 4..5, y 6..13: piers x 9 and x 13, pointed opening x 10..12, broken top and east edge
    for z in (4, 5):
        for x in range(9, 14):
            c.column(x, z, 6, 13, "S")
        for x in range(10, 13):
            for y in range(6, 12):
                c.set(x, y, z, ".")
        c.set(11, 12, z, ".")
        c.column(13, z, 12, 13, ".")                           # east edge broken
        c.set(12, 13, z, ".")
    c.set(10, 13, 5, ".")
    # steps up the west flank, x 1..2, from the ground at z 12 to the plateau
    for z, top in ((12, 0), (11, 1), (10, 2), (9, 3), (8, 4)):
        for x in (1, 2):
            if c.get(x, top, z) is None:
                c.column(x, z, 0, top, "S")

    def top_of(x, z):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        return max(ys) if ys else -1

    for x, z in ((4, 3), (13, 2), (14, 6)):                  # trees on the plateau flanks
        y0 = top_of(x, z) + 1
        h = 3 + hsh(x, z, 153) % 2
        c.column(x, z, y0, y0 + h - 1, "W")
        for i, rr in enumerate((1.7, 1.1)):
            for px, pz in disc(x + 0.5, z + 0.5, rr):
                if 0 <= px < w and 0 <= pz < d and c.get(px, y0 + h + i, pz) is None:
                    c.set(px, y0 + h + i, pz, "B")
    for x, z in ((3, 6), (7, 4), (11, 7), (6, 10), (2, 2), (12, 9)):
        c.set(x, top_of(x, z) + 1, z, "B")                    # moss and shrubs
    for x, z in ((7, 6), (9, 6), (8, 8)):
        c.set(x, 3, z, "A")                                   # roots dangling under the overhang
        if (x + z) % 2:
            c.set(x, 2, z, "A")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def castle_water_gate():
    """Brief: castle water gate. Two open crenellated round towers (west r 3.5 to y 23, east r 2.5 to y 18) with corbel lips, slits and
    upper windows; a stone bridge (deck top y 6) over a water channel through a 5-high arch; an upper stone arch between the towers (y 10..11);
    a plank walkway with wood rails at y 14 between tower doors; winding steps from the door up to the deck; ivy on the west tower.
    BATTLE_GATE node (one overworld battle per island)."""
    w, d = 18, 12
    door = (2, 11)
    c = Canvas("castle_water_gate", w, d, LANDMARK_PAL, "S",
               "battle (BATTLE_GATE), castle water gate: two round towers, bridge over a channel, plank walkway between the tops")
    for x in range(w):
        for z in range(d):
            c.set(x, -1, z, "Q" if 6 <= x <= 11 and z >= 6 or 9 <= x <= 11 and z < 6 else "S")

    def tower(cx, cz, r, top, seed):
        inner = set(disc(cx, cz, r - 1.0))
        ring = [p for p in disc(cx, cz, r) if p not in inner and 0 <= p[0] < w and 0 <= p[1] < d]
        for x, z in ring:
            c.column(x, z, 0, top, "S")
            if (x + z) % 2 == 0:
                c.set(x, top + 1, z, "S")                      # crenels
        for x, z in disc(cx, cz, r + 0.9):
            if (x, z) not in inner and (x, z) not in ring and 0 <= x < w and 0 <= z < d:
                c.set(x, top - 2, z, "S")                      # corbel lip
        for x, z in ring:
            dx, dz = x + 0.5 - cx, z + 0.5 - cz
            outward = dz < -r * 0.6 or (dx < -r * 0.6 if cx < 9 else dx > r * 0.6)
            if outward and abs(dx if abs(dz) > abs(dx) else dz) < 0.8:
                for y in range(3, top - 4, 4):
                    c.set(x, y, z, ".")                        # arrow slits
                    c.set(x, y + 1, z, ".")
                c.set(x, top - 5, z, ".")                      # small arched window near the top
                c.set(x, top - 4, z, ".")
        for x, z in inner:
            c.set(x, 0, z, "S")                                # floor
        return ring

    west = tower(4.5, 3.5, 3.5, 23, 161)
    east = tower(14.5, 3.5, 2.5, 18, 162)
    # lower bridge x 2..15, z 6..9, deck top y 6, water arch x 6..11 open to y 3 (y 4 over x 7..10), eroded front edge
    for x in range(2, 16):
        for z in range(6, 10):
            top = 6
            if z == 9 and hsh(x, z, 163) % 3 == 0:
                top = 5
            c.column(x, z, 0, top, "S")
    for x in range(6, 12):
        for z in range(6, 10):
            for y in range(0, 4):
                c.set(x, y, z, ".")
            if 7 <= x <= 10:
                c.set(x, 4, z, ".")
    for z in range(6, 10):
        c.column(16, z, 0, 2 + hsh(16, z, 164) % 2, "S")      # east abutment outcrop
    # upper stone arch between the towers, x 8..12, z 3..5, y 9..11 (shoulders at y 9)
    for x in range(8, 13):
        for z in range(3, 6):
            c.column(x, z, 10, 11, "S")
    for z in range(3, 6):
        c.set(8, 9, z, "S")
        c.set(12, 9, z, "S")
    # plank walkway at y 14 between tower doors, wood rails on posts, doors cut into both towers
    for x in range(8, 13):
        for z in (4, 5):
            if c.get(x, 14, z) is None:
                c.set(x, 14, z, "P")
    for x in (8, 10, 12):
        for z in (4, 5):
            if c.get(x, 15, z) is None:
                c.set(x, 15, z, "W")
    for x, z in ((7, 4), (7, 5), (8, 4), (8, 5), (12, 3), (12, 4), (12, 5)):
        if (x, z) in west or (x, z) in east:
            c.set(x, 15, z, ".")
            c.set(x, 16, z, ".")
    for x, z in ((7, 3), (8, 3)):
        if (x, z) in west:
            c.set(x, 14, z, "S")
    # winding steps from the door at (2, 11) up the west bank onto the deck
    for (x, z, top) in ((2, 10, 0), (1, 10, 1), (0, 10, 2), (0, 9, 3), (0, 8, 4), (1, 8, 5), (1, 9, 5), (1, 7, 5)):
        c.column(x, z, 0, top, "S")
    c.set(0, 11, 0, "S")

    def top_of(x, z):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        return max(ys) if ys else -1

    for (x, z) in west:                                       # ivy over the west face of the big tower
        if x <= 2 and 2 <= z <= 6:
            for y in range(0, 21):
                if c.get(x, y, z) == "S" and hsh(x, y * 7 + z, 165) % 3:
                    c.set(x, y, z, "A")
    for x, z in ((2, 7), (15, 6), (5, 6), (7, 10), (13, 9)):
        c.set(x, top_of(x, z) + 1, z, "B")
    for x, z in ((1, 2), (16, 1)):
        if c.get(x, 20, z) == "S":
            c.set(x, 21, z, "B")                              # moss on the corbel ledges
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def ruin_scaffold_tower():
    """Brief: ruined scaffold tower courtyard. Snapped open round tower (back left, south face collapsed), roofless hall with arched windows
    (back right), wide steps up the east side to a platform at y 4, a wood palisade and a plank scaffold on posts between them, a low round
    well with a plank cover, dead trees, paving with gaps. BATTLE_SCAFFOLD node (one overworld battle per island)."""
    w = d = 16
    door = (8, 15)
    c = Canvas("ruin_scaffold_tower", w, d, dict(LANDMARK_PAL, T="road"), "S",
               "battle (BATTLE_SCAFFOLD), ruined courtyard: snapped round tower, roofless hall, steps, wood scaffold, covered well")
    for x in range(w):
        for z in range(d):
            if hsh(x, z, 171) % 10 >= 3:
                c.set(x, -1, z, "T")                           # paving, 30% of the tiles gone
    # snapped round tower, centre (4.5, 3.5) r 3.5, south face collapsed to rubble
    inner = set(disc(4.5, 3.5, 2.5))
    for x, z in disc(4.5, 3.5, 3.5):
        if (x, z) in inner or not (0 <= x < w and 0 <= z < d):
            continue
        if z + 0.5 - 3.5 > 1.2:
            c.column(x, z, 0, hsh(x, z, 172) % 2, "S")         # collapsed front
            continue
        c.column(x, z, 0, 8 + hsh(x, z, 173) % 4, "S")         # snapped top, highest y 11
    for x, z in inner:
        c.set(x, -1, z, "S")
    # roofless hall x 11..15, z 1..6: back and east walls stand higher, west and front walls broken, arched windows in the front
    for x in range(11, 16):
        for z in range(1, 7):
            if x in (11, 15) or z in (1, 6):
                hi = 9 if z == 1 or x == 15 else 6
                c.column(x, z, 0, hi - hsh(x, z, 174) % 3, "S")
    for x in (12, 14):
        for y in (1, 2, 3):
            c.set(x, y, 6, ".")                                # arched windows (1 wide: the 5-wide front fits two with piers)
        c.set(x, 4, 6, "S")
    c.box(12, 2, 14, 5, -1, -1, "S")                           # hall floor
    # wide steps x 11..15, z 7..13, rising from the south (ground) to the platform at y 4
    for z, top in ((7, 4), (8, 4), (9, 3), (10, 2), (11, 1), (12, 0), (13, 0)):
        for x in range(11, 16):
            c.column(x, z, 0, top, "S")
    # wood palisade x 7..10 at z 1 (jagged), plank scaffold x 7..10, z 3..5 at y 4 on corner posts, a ladder down to the court
    for x in range(7, 11):
        if c.get(x, 0, 1) is None:
            c.column(x, 1, 0, 6 + hsh(x, 1, 175) % 3, "W")
    for x, z in ((7, 3), (10, 3), (7, 5), (10, 5)):
        if c.get(x, 0, z) is None:
            c.column(x, z, 0, 3, "W")
    c.box(7, 3, 10, 5, 4, 4, "P")
    c.column(9, 6, 0, 3, "W")                                  # ladder
    # low round well, centre (3.5, 11.5), stone ring y 0..1 under a plank cover at y 2
    for x, z in disc(3.5, 11.5, 2.0):
        c.column(x, z, 0, 1, "S")
        c.set(x, 2, z, "P")
    for x, z in disc(3.5, 11.5, 1.0):
        c.set(x, 0, z, ".")
        c.set(x, 1, z, ".")

    def top_of(x, z):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        return max(ys) if ys else -1

    for x, z in ((4, 0), (1, 8), (15, 9)):                    # bare dead trees
        y0 = top_of(x, z) + 1
        h = 3 + hsh(x, z, 176) % 2
        c.column(x, z, y0, y0 + h - 1, "W")
        bx = x + (1 if x < 8 else -1)
        c.set(bx, y0 + h - 1, z, "W")
        if hsh(x, z, 177) % 2:
            c.set(x, y0 + h, z, "W")                           # snapped tip
    for x, z in ((1, 14), (12, 15), (7, 6), (6, 9)):
        c.set(x, top_of(x, z) + 1, z, "B")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def ruin_arched_terrace():
    """Brief: ruined arched terrace. A raised road-paved terrace (deck y 4, x 4..11, z 4..9) over an open undercroft on pillars, a crenelated
    balustrade along its open edges, a tall rear wall (to y 11, snapped) with a pointed arch at terrace level, an L-shaped left wall
    stepping down toward the front, straight stairs up the east side, rubble and weeds. BATTLE_TERRACE node (one overworld battle per island)."""
    w, d = 16, 14
    door = (8, 13)
    c = Canvas("ruin_arched_terrace", w, d, dict(LANDMARK_PAL, T="road"), "S",
               "battle (BATTLE_TERRACE), ruined arched terrace: deck on pillars, balustrade, tall rear wall with an arch, side stairs")
    c.box(0, 0, w - 1, d - 1, -1, -1, "T")                    # paved ground
    # rear wall x 2..11, z 2..3, ground to a snapped top (y 9..11); pointed arch x 6..9 from the terrace level y 5 to y 9
    for x in range(2, 12):
        for z in (2, 3):
            c.column(x, z, 0, 9 + hsh(x, z, 181) % 3, "S")
        for z in (2, 3):
            if 6 <= x <= 9:
                for y in range(5, 9):
                    c.set(x, y, z, ".")
                if x in (7, 8):
                    c.set(x, 9, z, ".")
    # left wall x 2..3, z 4..9, stepping down toward the front, broken halfway
    for z in range(4, 10):
        for x in (2, 3):
            top = 7 - (z - 4) // 2 * 2 - hsh(x, z, 182) % 2
            if z >= 7 and hsh(x, z, 183) % 3 == 0:
                top = 1 + hsh(x, z, 184) % 2                  # broken section
            c.column(x, z, 0, top, "S")
    # terrace deck x 4..11, z 4..9: stone course at y 3, road paving at y 4; pillars and a front beam over the undercroft
    c.box(4, 4, 11, 9, 3, 3, "S")
    c.box(4, 4, 11, 9, 4, 4, "T")
    for x, z in ((6, 9), (11, 9), (8, 6), (11, 6)):
        c.column(x, z, 0, 2, "S")
    for x in range(4, 12):                                    # undercroft arches: the front beam dips at the pillars
        if x in (5, 6, 7, 10, 11):
            c.set(x, 2, 9, "S")
    # balustrade y 5 along the open edges (front z 9, east x 11 except the stair landing), crenelated
    for x in range(4, 12):
        c.set(x, 5, 9, "S")
        if x % 2 == 0:
            c.set(x, 6, 9, "S")
    for z in range(6, 10):
        c.set(11, 5, z, "S")
        if z % 2 == 0:
            c.set(11, 6, z, "S")
    # stairs x 12..13, from the front (z 9, ground) up to the landing at z 4..5 (y 4)
    for z, top in ((9, 0), (8, 1), (7, 2), (6, 3), (5, 4), (4, 4)):
        for x in (12, 13):
            c.column(x, z, 0, top, "S")
    # rubble at the pillar bases and wall corners, weeds
    for x, z in ((5, 10), (7, 10), (12, 10), (4, 2), (1, 9), (10, 1), (4, 10)):
        c.set(x, 0, z, "S")
    for x, z in ((3, 11), (5, 9), (13, 11), (1, 4)):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        c.set(x, (max(ys) if ys else -1) + 1, z, "B")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def ruin_flooded_gate():
    """Brief: ruined flooded gate. A freestanding 2-thick facade (x 2..11) with a 3x4 arch and two small windows, its upper half gone to jagged
    spires (peak y 11 off-centre west); a raised platform east of it with balustrade remnants and a snapped pillar; main stairs and a
    crumbled second flight in front; a snapped pillar at the stair foot; a flooded pool in the south-east with a fallen branch.
    BATTLE_FLOOD node (one overworld battle per island)."""
    w, d = 18, 14
    door = (6, 13)
    c = Canvas("ruin_flooded_gate", w, d, dict(LANDMARK_PAL, T="road"), "S",
               "battle (BATTLE_FLOOD), ruined flooded gate: jagged arch facade, raised platform, broken stairs, flooded pool")
    c.box(2, 1, 16, 6, -1, -1, "T")                           # paving under the facade and platform
    # facade x 2..11, z 3..4: jagged profile, spires at the west; arch x 5..7 (y 0..3) under an intact lintel; windows x 3 and x 9 (y 1..2)
    profile = {2: 8, 3: 11, 4: 10, 5: 6, 6: 5, 7: 6, 8: 7, 9: 6, 10: 9, 11: 5}
    for x, top in profile.items():
        for z in (3, 4):
            t = top - (1 if z == 4 and hsh(x, z, 191) % 2 else 0)
            c.column(x, z, 0, t, "S")
        for z in (3, 4):
            if 5 <= x <= 7:
                for y in range(0, 4):
                    c.set(x, y, z, ".")
            if x in (3, 9):
                c.set(x, 1, z, ".")
                c.set(x, 2, z, ".")
    # raised platform x 12..16, z 2..6, top y 2; balustrade remnants y 3 on the outer edges; snapped pillar at (15, 4)
    c.box(12, 2, 16, 6, 0, 2, "S")
    for x in range(12, 17):
        for z in range(2, 7):
            outer = x == 16 or z in (2, 6)
            if outer and hsh(x, z, 192) % 10 < 3:
                c.set(x, 3, z, "S")
    c.column(15, 4, 3, 6, "S")
    # main stairs x 2..4 up to the facade (z 7 ground, z 5 top y 2); crumbled flight x 7..9, z 5..6
    for z, top in ((7, 0), (6, 1), (5, 2)):
        for x in range(2, 5):
            c.column(x, z, 0, top, "S")
    for z, top in ((6, 0), (5, 1)):
        for x in range(7, 10):
            if hsh(x, z, 193) % 2:
                c.column(x, z, 0, top, "S")
    c.column(2, 8, 0, 3, "S")                                 # snapped pillar at the stair foot
    # flooded pool in the south-east, a fallen branch beside it
    for z in range(8, 14):
        for x in range(12, 17):
            if 13 <= x <= 15 or (z >= 12 and x >= 12 and x <= 15) or (x == 16 and 9 <= z <= 11):
                if not (z == 13 and x == 15):
                    c.set(x, -1, z, "Q")
    for x, z in ((10, 10), (8, 11), (10, 12), (9, 11), (12, 11)):
        c.set(x, 0, z, "W")
    for x, z in ((6, 8), (11, 6), (1, 4), (5, 7)):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        c.set(x, (max(ys) if ys else -1) + 1, z, "B")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def ruin_chapel_shrine():
    """Brief: ruined chapel shrine. Roofless shell (walls x 1 and x 9, z 1..11) stepping down from the back (y 7) to the front (y 2), a snapped
    back gable (peak y 11, off-centre west) with a broken gothic window, front wall gone but for corner stubs, paved floor one step up,
    altar block at the back, bench, debris and a fallen door inside, buttress stumps, a bare dead tree leaning out past the back-right corner.
    BATTLE_CHAPEL node (one overworld battle per island)."""
    w, d = 12, 16
    door = (6, 15)
    c = Canvas("ruin_chapel_shrine", w, d, LANDMARK_PAL, "S",
               "battle (BATTLE_CHAPEL), ruined chapel shrine: roofless shell, snapped gable, altar, dead tree")
    c.box(0, 0, w - 1, d - 1, -1, -1, "S")                    # slab
    c.box(2, 2, 8, 11, 0, 0, "S")                              # paved floor, one step up
    for x in range(3, 8):
        c.set(x, 0, 12, "S")                                   # entrance step
    # side walls x 1 and x 9, z 1..11: back y 7 down to the front y 2, irregular
    for z in range(1, 12):
        for x in (1, 9):
            top = 7 - (z - 1) * 5 // 10 - hsh(x, z, 201) % 2
            c.column(x, z, 0, max(top, 2), "S")
    # back gable z 1, x 1..9: peak y 11 at x 4, snapped; broken gothic window x 4..6 from y 4
    for x in range(2, 9):
        top = 11 - int(1.4 * abs(x - 4)) - (2 if x == 5 else 0) - (hsh(x, 1, 202) % 2 if x != 4 else 0)
        c.column(x, 1, 0, max(top, 6), "S")
    for x in range(4, 7):
        for y in range(4, 8):
            c.set(x, y, 1, ".")
    c.set(5, 8, 1, ".")
    # front stubs (z 11) beside the open front x 3..7
    for x in (2, 8):
        c.column(x, 11, 0, 2, "S")
    # altar x 3..7, z 2..3, top y 2
    c.box(3, 2, 7, 3, 0, 2, "S")
    # buttress stumps outside the side walls at z 4 and z 9
    for z in (4, 9):
        c.column(0, z, 0, 1, "S")
        c.column(10, z, 0, 1, "S")
    # interior wood: bench, debris, the broken door fallen against the front-left stub
    c.set(3, 1, 6, "W")
    c.set(4, 1, 6, "W")
    c.set(6, 1, 8, "W")
    c.set(7, 1, 8, "W")
    c.column(2, 10, 1, 3, "W")
    c.set(3, 1, 10, "W")
    # dead tree outside the back-right corner, leaning out: trunk at (11, 1), upper trunk at (11, 0), bare branches to y 11
    c.column(11, 1, 0, 5, "W")
    c.column(11, 0, 5, 9, "W")
    c.set(10, 7, 1, "W")
    c.set(10, 8, 1, "W")
    c.set(10, 10, 0, "W")
    c.set(11, 10, 0, "W")
    c.set(11, 11, 0, "W")
    c.set(10, 6, 2, "W")
    for x, z in ((2, 13), (9, 13), (2, 3), (8, 3)):
        ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
        c.set(x, (max(ys) if ys else -1) + 1, z, "B")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def _top_of(c, x, z):
    ys = [p[1] for p in c.v if p[0] == x and p[2] == z]
    return max(ys) if ys else -1


def _line_cave(c, box, keys=("R", "S")):
    """Rock (or stone) facing an empty cell inside box = (x0, x1, z0, z1, y0, y1) turns into the dark cave lining (C)."""
    x0, x1, z0, z1, y0, y1 = box
    for x in range(x0, x1 + 1):
        for z in range(z0, z1 + 1):
            for y in range(y0, y1 + 1):
                if c.get(x, y, z) is not None:
                    continue
                for dx, dy, dz in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, -1)):
                    p = (x + dx, y + dy, z + dz)
                    if c.v.get(p) in keys:
                        c.set(*p, "C")


def ruin_crag_castle():
    """Brief: ruined crag castle. Two rock crags (top y 4, a dark cave in the west one) carry a thick open round tower with a broken square
    spire behind it (to y 21) on the west, and a small round tower (door at crag level) with a tall broken rear wall and an arched window on
    the east; central stairs climb to a landing under a crenelated arch between them. BATTLE_CRAG node (one overworld battle per island)."""
    w, d = 24, 14
    door = (11, 13)
    c = Canvas("ruin_crag_castle", w, d, LANDMARK_PAL, "S",
               "battle (BATTLE_CRAG), ruined crag castle: rock crags, round towers, broken spire, central arch over stairs")
    c.box(0, 0, w - 1, d - 1, -1, -1, "S")
    # crags: rock to a jagged top at y 4
    for x0, x1 in ((1, 8), (16, 21)):
        for x in range(x0, x1 + 1):
            for z in range(7, 13):
                edge = x in (x0, x1) or z == 12
                c.column(x, z, -1, 4 - (1 if edge and hsh(x, z, 211) % 3 == 0 else 0), "R")
    for x in range(2, 5):                                     # cave in the west crag, open to the south
        for z in range(9, 13):
            for y in range(0, 3):
                c.set(x, y, z, ".")
    _line_cave(c, (2, 4, 9, 12, 0, 2), keys=("R",))

    def round_tower(cx, cz, r, top, seed):
        inner = set(disc(cx, cz, r - 1.0))
        ring = [p for p in disc(cx, cz, r) if p not in inner and 0 <= p[0] < w and 0 <= p[1] < d]
        for x, z in ring:
            t = top - (hsh(x, z, seed) % 3 if hsh(x, z, seed + 1) % 3 == 0 else 0)   # crumbling edge
            c.column(x, z, 0, t, "S")
            if t == top and (x + z) % 2 == 0:
                c.set(x, top + 1, z, "S")
        for x, z in inner:
            c.column(x, z, 0, 4 if z >= 7 else 0, "S")        # floor at crag height
        return ring

    round_tower(4.5, 5.5, 3.5, 13, 212)
    east = round_tower(18.5, 5.5, 2.5, 11, 213)
    for y in range(5, 8):
        c.set(18, y, 7, ".")                                  # east tower door at crag level
    c.set(18, 8, 7, "S")
    # west rear spire x 2..5, z 1..4: hollow square, snapped top y 18..21
    for x in range(2, 6):
        for z in range(1, 5):
            if x in (2, 5) or z in (1, 4):
                c.column(x, z, 0, 21 - hsh(x, z, 214) % 4, "S")
    # east rear wall x 17..21, z 1..3, to y 15, top-right corner gone, arched window x 18..19 at y 9..11
    for x in range(17, 22):
        for z in range(1, 4):
            top = 15 - hsh(x, z, 215) % 2
            if x >= 20:
                top = 15 - (x - 19) * 4                       # missing top-right corner
            c.column(x, z, 0, top, "S")
    for x in (18, 19):
        for z in range(1, 4):
            for y in range(9, 12):
                c.set(x, y, z, ".")
    # central arch x 9..14, z 3..6: piers x 9 and x 14, landing block (top y 4), opening y 5..9, span y 10..11, broken crenels
    for z in range(3, 7):
        c.column(9, z, 0, 11, "S")
        c.column(14, z, 0, 11, "S")
        for x in range(10, 14):
            c.column(x, z, 0, 4, "S")
            c.column(x, z, 10, 11, "S")
        for x in (10, 13):
            c.set(x, 9, z, "S")                               # rounded shoulders
    for x in range(9, 15):
        if x % 2 == 0 and hsh(x, 3, 216) % 3:
            c.set(x, 12, 3, "S")
    # central stairs x 9..13, from the ground at z 12 up to the landing at z 7 (y 4)
    for z, top in ((12, 0), (11, 1), (10, 2), (9, 3), (8, 4), (7, 4)):
        for x in range(9, 14):
            c.column(x, z, 0, top, "S")
    for x, z in ((4, 7), (8, 6), (15, 6), (17, 7)):           # ivy down the faces
        for y in range(1, 12):
            if c.get(x, y, z) == "S" and hsh(x, y, 217) % 3:
                c.set(x, y, z, "A")
    for x, z in ((2, 6), (7, 10), (16, 9), (20, 5)):
        c.set(x, _top_of(c, x, z) + 1, z, "B")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def ruin_hilltop_rotunda():
    """Brief: ruined hilltop rotunda. Three rock tiers (tops y 1, 4, 7, island cliff strata with grass tops) under a road-paved summit; the
    north half of a round shell (to y 17) with gothic windows and snapped pillars, the south half gone; a paved stair winding up the west
    flank from the door; a leaning tree inside; rubble and fallen drums on the tiers. BATTLE_HILL node (one overworld battle per island)."""
    w = d = 22
    door = (2, 21)                                            # brief 2, 20: the loader wants the door on the south edge row
    c = Canvas("ruin_hilltop_rotunda", w, d, dict(LANDMARK_PAL, T="road"), "S",
               "battle (BATTLE_HILL), ruined hilltop rotunda: three rock tiers, half round shell, winding stair, leaning tree")
    cx, cz = 11.5, 10.5

    def dist(x, z):
        return ((x + 0.5 - cx) ** 2 + (z + 0.5 - cz) ** 2) ** 0.5

    for x in range(w):
        for z in range(d):
            r = dist(x, z) + (hsh(x, z, 221) % 3) * 0.25      # jagged tier edges
            top = 7 if r <= 5.2 else 4 if r <= 7.2 else 1 if r <= 9.3 else -1
            if top < 0:
                continue
            c.column(x, z, -1, top, "R")
            if top == 7:
                c.set(x, 7, z, "T")                           # paved summit
    # shell r 4..5 on the summit rim: north half stands (jagged to y 17), south half gone; gothic windows; snapped pillars E and W
    for x in range(w):
        for z in range(d):
            r = dist(x, z)
            if not (4.0 <= r < 5.0):
                continue
            dz = z + 0.5 - cz
            dx = x + 0.5 - cx
            if dz > 0.8:
                if hsh(x, z, 222) % 3 == 0:
                    c.set(x, 8, z, "S")                       # stub of the fallen front
                continue
            if abs(dz) <= 0.8:
                c.column(x, z, 8, 9 + hsh(x, z, 223) % 3, "S")   # snapped pillars E and W
                continue
            c.column(x, z, 8, 13 + hsh(x, z, 224) % 5, "S")
            if abs(dx) < 1.2 or (abs(abs(dx) - abs(dz)) < 1.0 and dz < -1.5):
                for y in range(10, 14):
                    c.set(x, y, z, ".")                       # gothic windows N, NE, NW
    # winding stair: from the door up the west flank to the summit's west edge, paved treads on stone
    path = [(2, 20, 0), (2, 19, 0), (2, 18, 1), (2, 17, 1), (2, 16, 2), (2, 15, 2), (2, 14, 3), (2, 13, 3), (2, 12, 4), (2, 11, 4),
            (3, 10, 5), (4, 10, 5), (5, 10, 6), (6, 10, 6), (7, 10, 7)]
    for x, z, top in path:
        for ox, oz in ((0, 0), (1, 0) if z > 10 else (0, 1)):
            px, pz = x + ox, z + oz
            if _top_of(c, px, pz) <= top:
                c.column(px, pz, -1, top - 1, "S")
                c.set(px, top, pz, "T")
    # leaning tree inside the north-west, canopy over the centre
    c.column(10, 7, 8, 11, "W")
    c.column(11, 8, 12, 14, "W")
    c.set(10, 12, 8, "W")
    for x, z in disc(11.5, 8.5, 2.2):
        c.set(x, 15, z, "B")
    for x, z in disc(11.5, 8.5, 1.4):
        c.set(x, 16, z, "B")
    c.set(11, 17, 8, "B")
    # rubble and fallen pillar drums on the lower tiers, moss, ivy
    for x, z in ((15, 17), (7, 16), (17, 6), (4, 6), (16, 15), (6, 4)):
        c.set(x, _top_of(c, x, z) + 1, z, "S")
    for x, z in ((15, 12), (13, 16), (9, 14), (5, 9), (7, 6)):
        c.set(x, _top_of(c, x, z) + 1, z, "B")
    for x, z in ((13, 7), (10, 8), (14, 11), (13, 6), (9, 6)):
        for y in range(8, 14):
            if c.get(x, y, z) == "S":
                c.set(x, y, z, "A")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def castle_heavy_gatehouse():
    """Brief: heavy gatehouse (same brief as castle_barbican_gate). A thick crenelated block (top y 8) with an arched tunnel x 7..12 through
    its north part, two wings flanking an open passage to the south, stairs up the outside of both wings to landings at y 4 with arched
    side doors, a cracked road through the gate, heavy ivy on the front-left. BATTLE_GATEHOUSE node (one overworld battle per island)."""
    w, d = 20, 18
    door = (10, 17)
    c = Canvas("castle_heavy_gatehouse", w, d, dict(LANDMARK_PAL, T="road"), "S",
               "battle (BATTLE_GATEHOUSE), heavy gatehouse: crenelated block, arched tunnel, flanking stairs to side doors")
    for x in range(w):
        for z in range(d):
            if 7 <= x <= 12:
                if z < 12 or hsh(x, z, 231) % 10 >= 4:
                    c.set(x, -1, z, "T")                      # road, 40% of the approach tiles gone
            elif z < 12:
                c.set(x, -1, z, "S")
    rows = {0: (4, 15), 1: (3, 16), 2: (2, 17), 3: (2, 17), 4: (2, 17)}
    for z, (x0, x1) in rows.items():
        for x in range(x0, x1 + 1):
            c.column(x, z, 0, 8, "S")
    for z in range(5, 11):
        for x in list(range(2, 6)) + list(range(14, 18)):
            c.column(x, z, 0, 8, "S")
    for x in (2, 3, 16, 17):
        c.column(x, 11, 0, 8, "S")
    # tunnel x 7..12 through the block, arched (y 0..4, y 5 over x 8..11)
    for z in range(0, 5):
        for x in range(7, 13):
            for y in range(0, 5):
                c.set(x, y, z, ".")
        for x in range(8, 12):
            c.set(x, 5, z, ".")
    # crenels on every outer top edge, chipped
    for x in range(w):
        for z in range(d):
            if c.get(x, 8, z) == "S" and (x + z) % 2 == 0 and hsh(x, z, 232) % 5:
                nb = [(x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)]
                if any(c.get(px, 8, pz) is None for px, pz in nb):
                    c.set(x, 9, z, "S")
    # stairs outside both wings, from the ground at z 14 up to a landing at z 10 (top y 4), arched side doors into the wings
    for z, top in ((14, 0), (13, 1), (12, 2), (11, 3), (10, 4), (9, 4)):
        for x in (0, 1, 18, 19):
            c.column(x, z, 0, top, "S")
    for xs in ((2, 3), (16, 17)):
        for x in xs:
            for z in (9, 10):
                for y in range(5, 8):
                    c.set(x, y, z, ".")
    for x, z in ((0, 15), (19, 15), (1, 15)):
        c.set(x, 0, z, "S")                                   # outcrops at the stair feet
    for x in range(5, 8):                                     # ivy on the front-left, round the tunnel mouth
        for z in range(3, 9):
            for y in range(0, 9):
                if c.get(x, y, z) == "S" and (c.get(x + 1, y, z) is None or c.get(x, y, z + 1) is None) and hsh(x, y, 233) % 4:
                    c.set(x, y, z, "A")
    for x, z in ((5, 11), (14, 11), (2, 14), (17, 14)):
        c.set(x, _top_of(c, x, z) + 1, z, "B")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


def ruin_elevated_hall():
    """Brief: ruined elevated hall. A raised road-paved deck (top y 2) with a crumbling front edge, a tall L of walls in the rear-left (to
    y 15) with an arched doorway at deck level and a balcony (y 9) with a broken balustrade, a right wall sheared down toward the front
    with two windows, a sunken stair into a hole in the deck, wide front stairs, corner columns, a front-left fragment, rubble in the
    courtyard. BATTLE_HALL node (one overworld battle per island)."""
    w = d = 20
    door = (10, 19)
    c = Canvas("ruin_elevated_hall", w, d, dict(LANDMARK_PAL, T="road"), "S",
               "battle (BATTLE_HALL), ruined elevated hall: raised paved deck, tall rear-left wall with balcony, sheared right wall")
    c.box(2, 0, 17, 11, -1, -1, "S")
    # deck x 3..16, z 2..10, top y 2 paved; front edge crumbles; a hole x 11..12, z 8..10 with a stair down beside it
    for x in range(3, 17):
        for z in range(2, 11):
            if 11 <= x <= 12 and z >= 8:
                continue
            top = 2 if not (z == 10 and hsh(x, z, 241) % 3 == 0) else 1
            c.column(x, z, 0, top - 1, "S")
            c.set(x, top, z, "T")
    for z, top in ((8, 1), (9, 0), (10, 0)):
        for x in (13, 14):
            c.column(x, z, 0, top, "S")
            c.set(x, top + 1, z, ".")
    # rear wall z 0..1: left part x 2..9 to y 13..15, right part lower; arched doorway x 5..7 at deck level (y 3..6)
    for x in range(2, 18):
        for z in (0, 1):
            top = 15 - hsh(x, z, 242) % 3 if x <= 9 else 9 - hsh(x, z, 243) % 3
            c.column(x, z, 0, top, "S")
    for x in range(5, 8):
        for z in (0, 1):
            for y in range(3, 6):
                c.set(x, y, z, ".")
        c.set(6, 6, 0, ".")
        c.set(6, 6, 1, ".")
    # left wall x 2, z 2..11: tall to z 7, broken lower in front
    for z in range(2, 12):
        c.column(2, z, 0, 15 - hsh(2, z, 244) % 3 if z <= 7 else 4 - hsh(2, z, 245) % 2, "S")
    # balcony x 3..9, z 2..6 at y 9, balustrade at z 7 (y 10..11, broken 30%)
    c.box(3, 2, 9, 6, 9, 9, "S")
    for x in range(3, 10):
        c.set(x, 9, 7, "S")
        if hsh(x, 7, 246) % 10 >= 3:
            c.column(x, 7, 10, 11 if x % 2 else 10, "S")
    # right wall x 16..17, z 2..13, sheared from y 9 at the back down to y 2 at the front; two windows at y 4..6
    for z in range(2, 14):
        top = 9 - (z - 2) * 7 // 11
        for x in (16, 17):
            c.column(x, z, 0, top - (hsh(x, z, 247) % 2 if z > 3 else 0), "S")
    for zs in ((4, 5), (8, 9)):
        for z in zs:
            for x in (16, 17):
                for y in range(4, 7):
                    if c.get(x, y, z) is not None and _top_of(c, x, z) > 7:
                        c.set(x, y, z, ".")
    # front stairs x 6..9 from the ground (z 12) to the deck
    for z, top in ((11, 1), (12, 0)):
        for x in range(6, 10):
            c.column(x, z, 0, top, "S")
    # columns at the wall corners, front-left fragment
    for x, z, top in ((2, 2, 15), (2, 7, 13), (17, 2, 10), (17, 13, 3)):
        c.column(x, z, 0, top, "S")
    for x in (2, 3):
        for z in range(15, 18):
            c.column(x, z, 0, 2 - hsh(x, z, 248) % 2, "S")
    c.column(2, 16, 0, 3, "S")
    for x, z in ((5, 14), (13, 15), (8, 17), (15, 13), (11, 13), (4, 18), (14, 18)):
        c.set(x, 0, z, "S")                                   # rubble in the courtyard
    for x, z in ((3, 13), (7, 16), (18, 14), (12, 10)):
        c.set(x, _top_of(c, x, z) + 1, z, "B")
    c.prune()
    for y in (1, 2):
        assert c.get(door[0], y, door[1]) is None, "door blocked"
    c.save()
    _set_door(c, door)


if __name__ == "__main__":
    ruin_mountain_pass()
    scenery_cave_gate()
    ruin_gothic_rotunda()
    ruin_arena_fortress()
    ruin_courtyard_stairway()
    ruin_overgrown_temple()
    scenery_hollow_trunk()
    scenery_cliff_cave()
    ruin_overhang_arch()
    castle_water_gate()
    ruin_scaffold_tower()
    ruin_arched_terrace()
    ruin_flooded_gate()
    ruin_chapel_shrine()
    ruin_crag_castle()
    ruin_hilltop_rotunda()
    castle_heavy_gatehouse()
    ruin_elevated_hall()
