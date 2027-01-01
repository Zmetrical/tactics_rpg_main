"""The caves' floor plans (owner, 2026-12-02: differentiate the caves, natural, extravagant, ambitious). Each plan reshapes the ground of one
cave in mountain_scenes.cave() before its walls are carved: a nave with a ribbed vault, terraced pools, a spiral ledge round a rock tower, a
dome with an oculus, a lake with a causeway to an island of drowned ruins. The elite 1 cave keeps the owner's photo layout (mountain_scenes._arch).

A plan gets `k` (a namespace: h, skin, F floor, R rock, size, c middle, rock(x, layer, z), hs(salt, x, z)) and fills in what it adds:
  k.cubes   (x, layer, z) cubes of rock set after the ground, ribs and arches overhead
  k.pool    cells of water (drawn over the cell's own height)
  k.props   ("at", model, x, z, level) | ("flat", model, x, z) | ("stand", model, x, z): dressing
  k.solid   cells nothing may stand on or cross
  k.dais    True where the miniboss dais and altar stay
The arena is the disc of radius 3 round (c, c + 3): every plan keeps it flat and dry."""
import math
from blocks import Blocks


def _inside(k, x, z):
    return (x, z) in k.h and k.h[(x, z)] < k.R


def _set(k, x, z, lv, kind=None):
    if _inside(k, x, z):
        k.h[(x, z)] = lv
        k.skin[(x, z)] = kind if kind is not None else k.rock(x, lv, z)


def nave(k):
    """Echoing Hall: a long nave, raised side aisles, pairs of pillars to the roof with a rib of rock across the nave from each pair, and
    stalactites hanging from the ribs."""
    c, F, R, size = k.c, k.F, k.R, k.size
    for z in range(5, size - 5):
        for x in list(range(c - 7, c - 4)) + list(range(c + 5, c + 8)):
            _set(k, x, z, F + 1 + (k.hs("aisle", x, z) % 9 == 0))
    for zp in range(6, size - 6, 4):
        for xp in (c - 4, c + 4):
            for z in (zp, zp + 1):
                _set(k, xp, z, R, Blocks.STONE)
        for x in range(c - 3, c + 4):
            top = 19 - (abs(x - c) >= 2)
            k.cubes += [(x, top - 1, zp), (x, top, zp)]
        for x in range(c - 3, c + 4, 2):
            k.props.append(("at", "c_wf_stalactites", x, zp, 17 - (abs(x - c) >= 2)))
        for x in range(c - 3, c + 4, 3):                       # the rib's second row, thinner, so it reads as a vault and not a beam
            if k.hs("rib2", x, zp) % 2:
                k.cubes.append((x, 19, zp + 1))


def terraces(k):
    """Dripping Hall: three rimstone terraces stepping up toward the north wall, a pool across each, a gap in each pool on alternate sides."""
    c, F = k.c, k.F
    for (z0, g), gap in zip(((4, F + 3), (6, F + 2), (8, F + 1)), ((c - 3, c - 2), (c + 2, c + 3), (c - 1, c))):
        for x in range(4, k.size - 4):
            _set(k, x, z0, g)
            wet = c - 5 <= x <= c + 5 and x not in gap
            _set(k, x, z0 + 1, g - 1 if wet else g)
            if wet:
                k.pool.append((x, z0 + 1))
    for x in range(4, k.size - 4):                             # the rim of each pool, a lip of rock at its foot
        for z in (5, 7, 9):
            if k.hs("lip", x, z) % 3 == 0 and (x, z) not in k.pool:
                _set(k, x, z, k.h.get((x, z), F) + 1)


def peaks(k):
    """The wall ring is no flat box (Pinterest references, 2026-12-02: the cube is the sculpture): ragged peaks above the roof line, tallest at the corners."""
    for (x, z), lv in list(k.h.items()):
        if lv >= k.R:
            corner = min(x, k.size - 1 - x) < 6 and min(z, k.size - 1 - z) < 6
            k.h[(x, z)] = min(k.R + 1 + k.hs("peak", x // 2, z // 2) % 5 + (4 if corner else 0), 28)


def rag_windows(k, holes, tunnels):
    """The openings carved through the walls, made natural (owner, 2026-12-02: they had square-cut edges): each column of an opening gets its own
    top and foot, a level or two up or down, and the columns at an opening's ends close in, so the outline is a ragged, rounded hole in layered rock."""
    cols = {}
    for x, layer, z in holes:
        if (x, z) in tunnels:
            continue
        lo, hi = cols.get((x, z), (layer, layer))
        cols[(x, z)] = (min(lo, layer), max(hi, layer))
    for (x, z), lv in list(k.h.items()):                       # a lone pillar of wall left between two openings goes too: it read as a stray column
        if lv < k.R or (x, z) in cols or (x, z) in tunnels:
            continue
        for a, b in ((1, 0), (0, 1)):
            l, r = cols.get((x - a, z - b)), cols.get((x + a, z + b))
            if l and r:
                cols[(x, z)] = (max(l[0], r[0]), min(l[1], r[1]))
                break
    out = [q for q in holes if (q[0], q[2]) in tunnels]
    for (x, z), (lo, hi) in cols.items():
        neighbours = sum((x + a, z + b) in cols or (x + a, z + b) in tunnels for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        end = 2 if neighbours <= 1 else 0                     # an opening's end column: closed in from above and below
        top = hi - k.hs("win top", x, z) % 3 - end * 2
        foot = lo + (k.hs("win foot", x, z) % 3 == 0) + end
        out += [(x, layer, z) for layer in range(foot, top + 1)]
    return out


def layered_rim(k):
    """The wall's crown in layers: broad steps two levels high rising and falling round the cave, not single-tile spikes."""
    for (x, z), lv in list(k.h.items()):
        if lv >= k.R:
            v = sum(k.hs("rim", (x + a) // 4, (z + b) // 4) % 4 for a in (0, 2) for b in (0, 2))   # coarse and smoothed
            k.h[(x, z)] = k.R                         # the waterfall cave's wall height exactly (owner, 2026-12-02)


def spiral(k):
    """Deep Gallery, after the cliff-face voxel villages on Pinterest: a rock tower taller than the room with a warm sandstone-banded body, a ledge
    winding up it round and round to a summit with a brazier, a ribbon of waterfall pouring from the north wall into a pool, a ragged crest to the walls."""
    c, F = k.c, k.F
    peaks(k)
    cx = cz = c - 3
    top = F + 15
    tower = []
    for x in range(cx - 5, cx + 6):
        for z in range(cz - 5, cz + 6):
            if not _inside(k, x, z):
                continue
            r = math.hypot(x - cx, z - cz)
            if r > 4.4:
                continue
            tower.append((x, z))
            if r < 2.0:
                _set(k, x, z, top)
            else:
                a = (math.atan2(z - cz, x - cx) / (2 * math.pi)) % 1
                _set(k, x, z, F + 1 + int(13 * a))
    for x, z in tower:                                         # warm bands through the body, in the sandstone block, two layers at a time
        for layer in range(F + 1, k.h[(x, z)]):
            if ((layer - F) // 2) % 2 == 0:
                k.cubes.append((x, layer, z, Blocks.DRY))
    k.props.append(("stand", "brazier", cx, cz))
    for x in range(cx - 7, cx + 8):                            # fallen rock about the tower's foot
        for z in range(cz - 7, cz + 8):
            r = math.hypot(x - cx, z - cz)
            if 4.4 < r < 6.2 and _inside(k, x, z) and k.hs("scree", x, z) % 3 == 0 and math.hypot(x - k.c, z - k.c - 3) > 4:
                _set(k, x, z, F + 1 + (k.hs("scree h", x, z) % 3 == 0))
    wx = k.c + 3                                               # the fall: a pool under the north wall, three slices of falling water on its edge
    for x in range(wx - 2, wx + 3):
        for z in range(4, 7):
            if _inside(k, x, z):
                k.h[(x, z)], k.skin[(x, z)] = 1, Blocks.STONE
                k.pool.append((x, z))
    k.falls += [(wx - 1, 4, 142), (wx, 4, 150), (wx + 1, 4, 142)]
    k.keep_wall.append((wx - 3, wx + 3, 0, 4))
    k.dais = False


def dome(k):
    """Heart of the Mountain: ribs of rock rising from the walls to a ring at the apex over the dais, a round oculus in it, a pile of fallen
    rock on one side and a garden of moss and ferns round the dais where the light would fall."""
    c, F = k.c, k.F
    for dx, dz in ((1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1)):
        for r in range(3, 11):
            layer = 20 - (r - 3) // 2
            k.cubes += [(c + dx * r, layer - 1, c + dz * r), (c + dx * r, layer, c + dz * r)]
    for x in range(c - 3, c + 4):
        for z in range(c - 3, c + 4):
            if 1.8 <= math.hypot(x - c, z - c) <= 3.0:
                k.cubes += [(x, 20, z), (x, 21, z)]
    for x in range(c + 3, c + 9):
        for z in range(c + 4, c + 10):
            r = math.hypot(x - c - 6, z - c - 7)
            if r < 3.4 and _inside(k, x, z) and math.hypot(x - c, z - c - 3) > 3.2:
                _set(k, x, z, F + 1 + (r < 1.7) + (r < 0.8))
    for x in range(c - 6, c + 7):
        for z in range(c - 6, c + 7):
            r = math.hypot(x - c, z - c)
            if 2.8 < r < 5 and _inside(k, x, z) and k.h[(x, z)] == F:
                m = k.hs("garden", x, z) % 5
                if m < 3:
                    k.props.append(("flat", "c_wf_ferns" if m else "c_wf_glowmoss", x, z))
    k.dais = True


def grotto(k):
    """Drowned Grotto: a lake over most of the floor, a shore at the walls, an island under the arena, a winding causeway from each of the
    four ways in, and the ruins of something older standing half under the water."""
    c, F, size = k.c, k.F, k.size
    ax, az = c, c + 3
    keep = set()
    for x in range(size):
        for z in range(size):
            if math.hypot(x - ax, z - az) <= 5.4 and _inside(k, x, z):
                keep.add((x, z))
    for side in ("N", "S", "W", "E"):                          # the causeways: a 4-connected winding line from the shore to the island
        kink = [0, 0, 1, 1, 0, -1, -1, 0]
        for i in range(0, 14):
            off = kink[(i + k.hs("kink", ord(side), 0)) % 8]
            prev = kink[(i - 1 + k.hs("kink", ord(side), 0)) % 8]
            if side in "NS":
                x, z = c + off, (5 + i if side == "N" else size - 6 - i)
                cells = [(c + prev, z), (x, z)]
            else:
                x, z = (5 + i if side == "W" else size - 6 - i), c + off
                cells = [(x, c + prev), (x, z)]
            keep.update(cells)
    for x in range(size):
        for z in range(size):
            if not _inside(k, x, z):
                continue
            edge = min(x, z, size - 1 - x, size - 1 - z)
            if edge >= 5 and (x, z) not in keep:
                k.h[(x, z)], k.skin[(x, z)] = 1, Blocks.STONE
                k.pool.append((x, z))
    for x, z in list(k.pool):                                  # ruins: columns and a broken wall standing in the lake, brick over rock
        shore = any((x + dx, z + dz) in keep for dx in (-1, 0, 1) for dz in (-1, 0, 1))
        if not shore and (k.hs("ruin", x, z) % 9 == 0 or (z == c - 4 and k.hs("wall", x, z) % 3 and 7 <= x <= size - 8)):
            k.h[(x, z)], k.skin[(x, z)] = F + 1 + k.hs("ruin h", x, z) % 3, Blocks.BRICK
            k.pool.remove((x, z))
            k.solid.append((x, z))
    k.dais = False


def sunken_tree(k):
    """The Sunken Tree (owner's brief, 2026-12-02; blockout): the roof fell in long ago and a giant tree grew on the heap of fallen rock. The heap
    is a mound in the middle of the cave, the tree on its top; a moat of water round its north side, fed by a spring falling from the rim of the
    opening; the old cave floor survives as terraces up the west wall; the miners' crushed gallery stands on the east wall; a great root bridges
    from the gallery to the mound and root steps climb to it from the terraces, a loop. A lane at the wall's foot joins all twelve ways in and runs
    behind the fall. The south is the open fight floor."""
    c, F, R, size = k.c, k.F, k.R, k.size
    peaks(k)
    tx, tz, PEAK = c, c - 5, F + 7                             # the tree's foot (13, 8): north of the arena
    lane = {(x, z) for (x, z) in k.h if _inside(k, x, z) and any(k.h.get((x + a, z + b), 0) >= R for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    route = {}
    for x, z, lv in ((8, 8, F + 4), (9, 8, F + 5), (10, 8, F + 6),              # root steps up from the west terraces
                     (17, 8, F + 5), (16, 8, F + 6),                            # the great root from the gallery
                     (19, 13, F + 3), (19, 14, F + 2), (19, 15, F + 1),        # down from the gallery to the floor
                     (6, 16, F + 1), (6, 15, F + 1), (6, 14, F + 2)):          # up from the floor to the terraces
        route[(x, z)] = lv
    for (x, z) in list(k.h):
        if not _inside(k, x, z) or (x, z) in lane:
            continue
        r = math.hypot(x - tx, z - tz)
        d = math.hypot((x - tx) / 6.5, (z - tz - 0.5) / 4.2) + (k.hs("heap", x, z) % 10) / 60
        if (x, z) in route:
            _set(k, x, z, route[(x, z)], Blocks.WOOD if 8 <= x <= 17 and z == 8 else None)
        elif r < 1.6:                                          # the trunk (a model later)
            _set(k, x, z, R - 2, Blocks.WOOD)
            k.cubes += [(x, layer, z, Blocks.WOOD) for layer in range(F + 1, R - 2)]
        elif 5 <= x <= 7 and 6 <= z <= 17:                     # the terraces: the old floor, stepping up to the north
            _set(k, x, z, F + (3 if z <= 10 else 2 if z <= 13 else 1))
        elif 18 <= x <= 21 and 7 <= z <= 12:                   # the miners' gallery, a timber floor on the east wall
            _set(k, x, z, F + 4, Blocks.WOOD)
        elif r < 2.7:                                          # the top of the heap round the trunk
            _set(k, x, z, PEAK)
        elif d < 1.0:                                          # the heap's flanks, steep and broken
            _set(k, x, z, min(PEAK - 1, F + 1 + int(6 * (1 - d) ** 0.7) + k.hs("rubble", x, z) % 2))
        elif d < 1.45 and z <= tz + 3:                         # the moat, round its north side
            k.h[(x, z)], k.skin[(x, z)] = 1, Blocks.STONE
            k.pool.append((x, z))
        else:
            _set(k, x, z, F)
    for x, z in lane:
        _set(k, x, z, F)
    for x in range(8, 19):                                     # the moat runs right to the lane under the north wall: the fall's pool
        for z in (5, 6):
            if _inside(k, x, z) and (x, z) not in lane and (x, z) not in route and k.h[(x, z)] != 1:
                k.h[(x, z)], k.skin[(x, z)] = 1, Blocks.STONE
                k.pool.append((x, z))
    k.falls += [(9, 5, 142), (10, 5, 150), (11, 5, 142)]       # the spring, falling from the rim of the opening, the lane behind it
    for x in range(8, 13):                                     # the lip it pours over
        for z in (4, 5):
            for layer in range(R - 2 + (x in (8, 12)), R + 1):
                k.cubes.append((x, layer, z))
    for (x, z) in list(k.h):                                   # what is left of the roof: an overhang round a ragged opening over the heap
        if _inside(k, x, z) and z <= tz - 2 and math.hypot(x - tx, (z - tz) * 1.2) > 5.5 + k.hs("rim", x // 2, z // 2) % 3:
            k.cubes += [(x, layer, z) for layer in range(R - 1 + k.hs("roof", x, z) % 2, R + 1)]
    # the canopy is the tree model's (detail stage): left out of the blockout so the heap and the routes can be read
    k.dais = False
    k.altar = False


def broken_floor(k):
    """The Broken Floor (owner's brief, 2026-12-02; blockout): two caves stacked, a thick slab between them. The upper floor stands on solid rock at
    the back and overhangs the lower hall in front, held up by natural columns; part of it fell in on the east and lies heaped under a ragged hole,
    the way between the floors there; on the west a slab fell tilted and leans from the hall up to the upper floor. A dry stream groove crosses
    the upper floor. The fight is on the hall floor in front and on the slab above it."""
    c, F, R, size = k.c, k.F, k.R, k.size
    UP = F + 10                                               # the upper floor (owner: higher, extravagant): a hall eight levels tall under it
    peaks(k)
    for (x, z) in list(k.h):
        if not _inside(k, x, z):
            continue
        hole = 17 <= x <= 20 and 7 <= z <= 16
        ramp = 6 <= x <= 8 and 6 <= z <= 15
        if ramp:                                             # the tilted slab: one level a tile, from the hall up to the upper floor
            _set(k, x, z, F + min(10, 16 - z))
        elif hole:                                           # the heap of the fallen floor, a long slope up into the hole and onto the upper floor
            _set(k, x, z, F + max(1, min(10, 17 - z - (k.hs("heap", x, z) % 2 if x in (17, 20) else 0))))
        elif z <= 7:                                         # the back: the upper floor on solid rock
            _set(k, x, z, UP)
        else:
            _set(k, x, z, F)                                 # the lower hall
            if z <= 11 + k.hs("edge", x, 0) % 2:             # the overhang: the slab over the hall, its front edge ragged
                k.cubes += [(x, UP - 1, z), (x, UP, z)]
    for x, z in ((10, 9), (11, 9), (13, 11), (15, 8), (15, 9), (12, 12)):   # natural columns holding the slab up
        _set(k, x, z, UP)
    for x in range(5, 21):                                   # the dry stream groove across the upper floor, a level down, wandering
        z = 5 + (k.hs("groove", x // 3, 0) % 3) - 1
        if _inside(k, x, z) and k.h[(x, z)] == UP and not (6 <= x <= 8):
            _set(k, x, z, UP - 1)
    k.exit_level.update({"N0": UP, "N1": UP, "N2": UP, "E0": UP, "W2": UP})
    k.dais = False
    k.altar = False


def _noise(k, x, z, scale, salt):
    """Smooth value noise in 0..1, one lattice point every `scale` tiles."""
    fx, fz = x / scale, z / scale
    i, j = int(fx), int(fz)
    tx, tz = fx - i, fz - j
    tx, tz = tx * tx * (3 - 2 * tx), tz * tz * (3 - 2 * tz)
    v = lambda a, b: (k.hs(salt, a, b) % 100) / 100
    return (v(i, j) * (1 - tx) + v(i + 1, j) * tx) * (1 - tz) + (v(i, j + 1) * (1 - tx) + v(i + 1, j + 1) * tx) * tz


def _pads(k):
    """Each way in lands on a flat pad at the height of the shelf it opens on. Returns (landing cell per exit, pad cells)."""
    F, dirs = k.F, ((1, 0), (-1, 0), (0, 1), (0, -1))
    landing, pads = {}, set()
    for ex, cells in k.exits.items():                          # each way in lands on a flat pad at the height of the shelf it opens on
        dx, dz = {"N": (0, 1), "S": (0, -1), "W": (1, 0), "E": (-1, 0)}[ex[0]]
        x, z = cells[1]
        while (x, z) in k.h and not _inside(k, x, z):
            x, z = x + dx, z + dz
        lv = k.h.get((x, z), F)
        for cx, cz in cells:
            for step in range(0, 9):
                p = (cx + dx * step, cz + dz * step)
                if _inside(k, *p) and p not in k.clear and math.hypot(p[0] - cx, p[1] - cz) >= math.hypot(x - cx, z - cz) - 0.5 and step < 9:
                    if math.hypot(p[0] - x, p[1] - z) <= 2.2:
                        _set(k, *p, lv)
                        pads.add(p)                            # a ramp never re-lays a landing
        landing[ex] = (x, z)
    return landing, pads


def _join(k, inside, ax, az, pads):
    """Every stranded floor joined to the fight's ground (ax, az) by a ramp of fallen rock."""
    dirs = ((1, 0), (-1, 0), (0, 1), (0, -1))

    # join every shelf to the fight: from the unreached shelf nearest the fight, the shortest run of rubble long enough to climb one level a tile
    # down (or up) to ground that is reached; the run's tiles are re-laid as a ramp, cutting through whatever shelf it crosses
    def reached():
        seen, todo = {(ax, az)}, [(ax, az)]
        while todo:
            x, z = todo.pop()
            for dx, dz in dirs:
                n = (x + dx, z + dz)
                if n not in seen and _inside(k, *n) and abs(k.h[n] - k.h[(x, z)]) <= 1:
                    seen.add(n)
                    todo.append(n)
        return seen

    skip = set()
    for _ in range(300):
        reach = reached()
        lost = [p for p in inside if p not in reach and p not in skip]
        if not lost:
            break
        src = min(lost, key=lambda p: math.hypot(p[0] - ax, p[1] - az))
        comp, todo = {src}, [src]                              # the whole stranded shelf: a ramp may leave from any edge of it
        while todo:
            x, z = todo.pop()
            for dx, dz in dirs:
                n = (x + dx, z + dz)
                if n not in comp and _inside(k, *n) and abs(k.h[n] - k.h[(x, z)]) <= 1:
                    comp.add(n)
                    todo.append(n)
        parent, dist, todo, goal = {p: None for p in comp}, {p: 0 for p in comp}, list(comp), None
        while todo and goal is None:
            nxt = []
            for p in todo:
                for dx, dz in dirs:
                    n = (p[0] + dx, p[1] + dz)
                    if n in dist or not _inside(k, *n):
                        continue
                    dist[n], parent[n] = dist[p] + 1, p
                    start = p
                    while parent[start] is not None:
                        start = parent[start]
                    if n in reach and dist[n] >= abs(k.h[start] - k.h[n]):
                        goal = n
                        break
                    if math.hypot(n[0] - ax, n[1] - az) > 4.2 and n not in k.clear and n not in pads:   # never through the fight, a ramp or a landing
                        nxt.append(n)
                if goal:
                    break
            todo = nxt
        if goal is None:
            skip.update(comp)                                  # boxed in (by the fight's ground): the next one may still find a way
            continue
        path = [goal]
        while parent[path[-1]] is not None:
            path.append(parent[path[-1]])
        path.reverse()                                         # src .. goal
        hs, he, L = k.h[path[0]], k.h[goal], len(path) - 1
        for i, p in enumerate(path[1:-1], 1):                  # three tiles wide: a broad ramp of fallen rock, not a ladder of single tiles
            lv = round(hs + (he - hs) * i / L)
            q = path[i + 1]
            sx, sz = q[1] - p[1], q[0] - p[0]
            for w in (p, (p[0] + sx, p[1] + sz), (p[0] - sx, p[1] - sz)):
                if _inside(k, *w) and w not in k.clear and w not in pads and math.hypot(w[0] - ax, w[1] - az) > 4.2:
                    _set(k, *w, lv)
                    k.clear.add(w)
        k.clear.update(path)                                   # nothing may stand on a ramp: it is the only way


def _walls_and_strata(k, inside, ax, az, STEP):
    """Ledges thrown out from the walls, seams cut along the outside, strata bands through the rock, plain pale floors, no props, ragged windows."""
    F, R, size, dirs = k.F, k.R, k.size, ((1, 0), (-1, 0), (0, 1), (0, -1))
    for (x, z), lv in list(k.h.items()):                        # the walls are layered too: ledges of rock thrown out from them at three heights all round,
        if lv < R:                                              # and seams cut along the outside, so the whole cave reads as stacked floors, not a box
            continue
        for dx, dz in dirs:
            p = (x + dx, z + dz)
            if _inside(k, *p) and p not in k.clear and math.hypot(p[0] - ax, p[1] - az) > 4.2:
                for L in (F + STEP + 4, F + 2 * STEP + 4, R - 3):
                    if k.h[p] <= L - 5 and k.hs("ledge", x // 2 + L, z // 2) % 3:
                        k.ledges.append(((p[0], L, p[1]), (x, z)))   # kept only where the wall behind still stands at that height (cave())
                        if k.hs("ledge2", x, z + L) % 2:      # thicker here and there
                            k.ledges.append(((p[0], L - 1, p[1]), (x, z)))
                        q = (p[0] + dx, p[1] + dz)            # and deeper: a second tile out where the ledge runs long
                        if k.hs("ledge3", x // 3 + L, z // 3) % 3 == 0 and _inside(k, *q) and k.h[q] <= L - 5 and q not in k.clear:
                            k.ledges.append(((q[0], L, q[1]), (x, z)))
        if min(x, z, size - 1 - x, size - 1 - z) == 0:
            for L in range(F + 3, lv - 1, 4):
                if k.hs("seam", x // 3, z // 3 + L) % 4:
                    k.holes += [(x, L, z), (x, L + 1, z)]
    for x, z in inside:                                         # strata: the rock in bands two layers thick, dark and pale by turns, so every cliff shows its layers
        for layer in range(1, k.h[(x, z)]):
            k.cubes.append((x, layer, z, Blocks.CAVE if (layer // 2) % 2 else Blocks.CAVERN))
    k.dais = False
    k.altar = False
    for (x, z) in inside:                                      # the floors one plain pale stone, so the strata on the cliffs carry the pattern
        if k.h[(x, z)] < R:
            k.skin[(x, z)] = Blocks.CAVERN
    k.no_props = True
    k.rag_windows = True


def layered(k):
    """The Broken Floor, layered through the whole cave (owner, 2026-12-02: every part of the scene, front and sides too, on floors of different
    heights; not one structure on a flat floor). The cave is shelves of rock at four heights, five levels apart, their shapes grown from noise so no
    edge is ruled; the lowest shelf holds the fight in front, the shelves climb away from it on every side, the highest at the back. Every shelf
    overhangs the one below by a slab a tile deep (four levels of room under it), so the layers read as floors over floors; fallen rock makes
    the stairs between them."""
    c, F, R, size = k.c, k.F, k.R, k.size
    STEP, TIERS = 5, 3                                        # three grand floors (owner: four read as rubble)
    ax, az = c, c + 3
    layered_rim(k)

    noise = lambda x, z, scale, salt: _noise(k, x, z, scale, salt)

    inside = [cell for cell in k.h if _inside(k, *cell)]
    dirs = ((1, 0), (-1, 0), (0, 1), (0, -1))
    tier = {}
    for x, z in inside:
        far = math.hypot(x - ax, (z - az) * 1.3) / (size / 2)          # rising away from the fight, most toward the back
        back = max(0.0, (az - z) / size)
        t = 0.35 * noise(x, z, 9.0, "shelf") + 0.55 * far + 0.9 * back - 0.2
        if z > az:                                              # the front stays low, so the fight is seen over it
            t = min(t, 0.5)
        tier[(x, z)] = 0 if math.hypot(x - ax, z - az) <= 4.2 else max(0, min(TIERS - 1, int(t * TIERS)))
    for _ in range(3):                                          # smooth: a tile takes its neighbourhood's floor, so shelves are broad, not crumbs
        new = {}
        for x, z in inside:
            votes = [tier[(x + a, z + b)] for a in range(-2, 3) for b in range(-2, 3) if (x + a, z + b) in tier]
            new[(x, z)] = 0 if math.hypot(x - ax, z - az) <= 4.2 else max(set(votes), key=votes.count)
        tier = new
    for x, z in inside:
        _set(k, x, z, F + STEP * tier[(x, z)])
    for x, z in inside:                                         # nothing cut with a ruler: lips crumble a level, rock lies at the cliffs' feet
        if math.hypot(x - ax, z - az) <= 4.2:
            continue
        drops = [k.h[(x, z)] - k.h[(x + dx, z + dz)] for dx, dz in dirs if _inside(k, x + dx, z + dz)]
        if drops and max(drops) >= STEP and k.hs("crumble", x, z) % 3 == 0:
            _set(k, x, z, k.h[(x, z)] - 1)
        elif drops and min(drops) <= -STEP and k.hs("scree", x, z) % 2 == 0:
            _set(k, x, z, k.h[(x, z)] + 1)
    landing, pads = _pads(k)
    _join(k, inside, ax, az, pads)
    for ex, p in landing.items():                              # the tunnels meet their pads at the height the pads ended at
        k.exit_level[ex] = k.h.get(p, F)
    # the overhangs: each shelf thrown a tile out over the one below where there is room under it, a slab one layer thick
    for x, z in inside:
        top = k.h[(x, z)]
        for dx, dz in dirs:
            n = (x + dx, z + dz)
            if _inside(k, *n) and top - k.h[n] >= STEP and k.hs("lip", x, z) % 3:
                k.cubes.append((n[0], top, n[1]))
                if k.hs("drip", *n) % 2 == 0:                   # rock hanging from the slab's underside
                    k.props.append(("at", "c_wf_stalactites", n[0], n[1], top - 1))
    _walls_and_strata(k, inside, ax, az, STEP)


def _fan(x, z, fx, fz, top):
    """A cone of fallen rock: never more than a level a tile."""
    return top - int(math.hypot(x - fx, z - fz))


def _way(way, x, z):
    """A winding crest through (x, z, level) points: (level of the crest beside the cell, how far off it the cell is), the point nearest."""
    best = (0, 99.0)
    for (x0, z0, l0), (x1, z1, l1) in zip(way, way[1:]):
        t = max(0.0, min(1.0, ((x - x0) * (x1 - x0) + (z - z0) * (z1 - z0)) / ((x1 - x0) ** 2 + (z1 - z0) ** 2)))
        off = math.hypot(x - x0 - t * (x1 - x0), z - z0 - t * (z1 - z0))
        if off < best[1]:
            best = (round(l0 + (l1 - l0) * t), off)
    return best


def _bridges(k, inside, spans, climbs=()):
    """Natural bridges, ((x, z, level), (x, z, level), bow): sloping decks, deep where they spring, thin at the crown; solid where none may pass under."""
    dirs = ((1, 0), (-1, 0), (0, 1), (0, -1))
    for (x0, z0, l0), (x1, z1, l1), bow in spans:
        run = math.hypot(x1 - x0, z1 - z0)
        ux, uz = (x1 - x0) / run, (z1 - z0) / run
        deck = {}
        for x, z in inside:
            t = ((x - x0) * ux + (z - z0) * uz) / run
            if -0.01 <= t <= 1.01:
                side = abs((z - z0) * ux - (x - x0) * uz - bow * math.sin(math.pi * t))
                if side <= 1.05 or side <= 1.5 and k.hs("rag", x, z) % 4 == 0:
                    deck[(x, z)] = (round(l0 + (l1 - l0) * t), t)
        for (x, z), (lv, t) in deck.items():
            floors = [l for q, l, w, *_ in k.cubes if (q, w) == (x, z)] + [k.h[(x, z)]]
            room = lv - max(floors) - 1
            if room < 0:
                continue
            if room < 4:                                       # no room to walk under: solid rock
                if len(floors) == 1 and (x, z) not in climbs:      # a climb under it stays a climb
                    _set(k, x, z, lv)
                continue
            rim = any((x + a, z + b) not in deck for a, b in dirs)
            want = 1 + int(3 * abs(2 * t - 1) ** 2) + (not rim) + k.hs("belly", x, z) % 2   # an arch: deep at the ends, thin at the crown
            k.cubes += [(x, lv - i, z) for i in range(min(want, room - 3))]
            k.clear.add((x, z))


def _ceiling(k, roofed):
    """The template's ceiling over every opening in the walls: a ring of rock, its underside stepping."""
    R = k.R
    for x, z in roofed:
        low = max(k.h[(x, z)] + 5, R - 1 - k.hs("lintel", x // 3, z // 3) % 5 - (k.hs("tooth", x, z) % 4 == 0))
        k.cubes += [(x, layer, z) for layer in range(min(low, R - 1), R + 1)]


def rift(k):
    """The Dry Rift (owner's brief, 2026-12-02; blockout), composed for all four sides. A dry river enters at the north-west (11), bends round the
    fight in an S (4) and leaves at the south-east. Every corner is another landform: a tall block (18) over a hollow in the north-east, a broad shelf
    (15) in the west, a step (10) in the south-west, the river's mouth in the south-east, a low floor (11) in the east. Three bridges run three ways:
    the high one on the diagonal, the middle one east to west under it, the low one north to south down the west side; none roofs the fight. Each
    side's wall opens in another place, down to the floor behind it, under the template's ceiling ring and between its columns. Climbs are
    fans and winding spurs of fallen rock."""
    c, F, R, size = k.c, k.F, k.R, k.size
    ax, az = c, c + 3
    WLOW, LOW, MID, HIGH = F + 6, F + 7, F + 11, F + 14
    layered_rim(k)
    roofed = []
    for (x, z), lv in list(k.h.items()):                       # the walls opened to the floor behind: the river's way in, its mouth, the shelf's end, the hollow's side
        pier = x >= size - 3 and z >= size - 3 or 16 <= x <= 17 and z >= size - 3 or x >= size - 3 and 17 <= z <= 18 or x < 3 and z == 11   # columns
        if lv >= R and not pier and (z < 5 and 5 <= x <= 9 or z >= size - 4 and x >= 10 or x >= size - 4 and z >= 8 or x < 4 and 8 <= z <= 15):
            k.h[(x, z)] = F
            roofed.append((x, z))
    inside = [cell for cell in k.h if _inside(k, *cell)]
    far = lambda x, z: math.hypot(x - ax, z - az)
    fan = _fan
    ways = (((18.5, 13.3, MID), (18, 15.5, F + 9), (20.5, 17, LOW), (22.5, 20, F + 5), (20, 23, F + 2), (16, 22, F)),)   # x, z, level along a spur

    def spur(x, z):
        """A winding spur of fallen rock: a walked crest falling along its line, its flanks dropping away steeply; no step rows."""
        best = F
        for way in ways:
            for (x0, z0, l0), (x1, z1, l1) in zip(way, way[1:]):
                t = max(0.0, min(1.0, ((x - x0) * (x1 - x0) + (z - z0) * (z1 - z0)) / ((x1 - x0) ** 2 + (z1 - z0) ** 2)))
                off = math.hypot(x - x0 - t * (x1 - x0), z - z0 - t * (z1 - z0))
                best = max(best, round(l0 + (l1 - l0) * t) - max(0, int((off - 1.1) * 2.4)))
        return best

    bed = ((7, 0), (7, 4), (9, 6), (14, 8), (14, 11), (13, 16), (16, 20), (21, 23), (26, 24))

    def off_bed(x, z):
        best = 99.0
        for (x0, z0), (x1, z1) in zip(bed, bed[1:]):
            t = max(0.0, min(1.0, ((x - x0) * (x1 - x0) + (z - z0) * (z1 - z0)) / ((x1 - x0) ** 2 + (z1 - z0) ** 2)))
            best = min(best, math.hypot(x - x0 - t * (x1 - x0), z - z0 - t * (z1 - z0)))
        return best

    lip = set()
    for x, z in inside:
        ragged = 0.6 * (2 * _noise(k, x, z, 3.0, "rift edge") - 1)
        if far(x, z) <= 4.4 or 6 <= x <= 9 and 14 <= z <= 18:  # the fight, and the bay west of it
            lv = F
        elif off_bed(x, z) <= 2.4 + ragged or 10 <= x <= 15 and 9 <= z <= 13 or x >= 10 and z >= 18:
            lv = max(F, LOW - int(math.hypot(max(0, abs(x - 7) - 2), max(0, z - 4))), fan(x, z, 4, 5, MID) if z < 14 else F,
                     spur(x, z) if x >= 14 and z >= 14 else F, fan(x, z, 10, 25, F + 4) if z >= 20 else F)
            if lv > F:
                k.clear.add((x, z))
        elif x <= 9:
            if 8 <= x and 8 <= z <= 13:
                lv = WLOW
                lip.add((x, z))                                # the lip under the shelf: reached by the bridges
            else:
                lv = MID if z <= 13 else MID if x <= 2 and z <= 15 else WLOW
        elif z <= 10:
            lv = HIGH
        else:
            lv = MID if 18 <= x <= 19 and z <= 13 else LOW
        _set(k, x, z, lv)
    for fx, fz, top, base in ((4, 13, MID, WLOW), (19, 10, HIGH, MID)):   # fans from a floor to the one below
        for x, z in inside:
            if k.h[(x, z)] == base and (x, z) not in lip and fan(x, z, fx, fz, top) > base:
                _set(k, x, z, fan(x, z, fx, fz, top))
                k.clear.add((x, z))
    for x, z in inside:                                        # the spur where it crosses the east floor, and the ledge the east way in opens on
        if k.h[(x, z)] == LOW and x >= 17 and z >= 12 and spur(x, z) > LOW:
            _set(k, x, z, spur(x, z))
            k.clear.add((x, z))
        if x == 17 and 11 <= z <= 14:                          # the middle bridge's landing climbs to the spur's head
            _set(k, x, z, F + z - 4)
            k.clear.add((x, z))
        if x >= 22 and 19 <= z <= 21:
            _set(k, x, z, F + 5)
            k.clear.discard((x, z))
    landing, pads = _pads(k)
    _join(k, [p for p in inside if p not in lip], ax, az, pads)
    for ex, p in landing.items():
        k.exit_level[ex] = k.h.get(p, F)
    hollow = {(x, z) for x in range(20, 23) for z in (8, 9, 10) if k.h.get((x, z)) == HIGH}
    k.holes += [(x, layer, z) for x, z in hollow for layer in range(LOW + 1, LOW + 5)]
    _bridges(k, inside, (((9, 11, WLOW), (16, 11, LOW), 0.5), ((8, 13, WLOW), (8, 19, WLOW), 0.4), ((7, 12, MID), (17, 7, HIGH), -0.5)))
    _ceiling(k, roofed)
    _walls_and_strata(k, inside, ax, az, 7)
    cut = {(x, layer, z) for x, layer, z in k.holes}
    k.cubes = [q for q in k.cubes if q[:3] not in cut]         # the strata may not fill the hollow


def _floors(k, inside):
    """The cells of every floor worth reaching: a column's top or a few stray tiles get no ramp of their own."""
    left, out = set(inside), []
    while left:
        part = {left.pop()}
        todo = list(part)
        while todo:
            x, z = todo.pop()
            for n in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)):
                if n in left and abs(k.h[n] - k.h[(x, z)]) <= 1:
                    left.discard(n)
                    part.add(n)
                    todo.append(n)
        if len(part) > 5:
            out += [p for p in inside if p in part]
    return out


def _compose(k, shape, opened, columns=(), ways=(), spans=(), hollows=(), decks=None, lips=True):
    """A cave of floors, for every camera turn, in the template's frame: `shape(x, z)` gives each cell's floor, `opened(x, z)` the wall cells opened to
    the floor behind them (under the ceiling ring, the corners and `columns` left standing), `ways` winding climbs, `spans` natural bridges, `hollows`
    (cell, floor, room) rooms cut under a floor, `decks` (cell -> level) an upper floor over the one below. The fight's ground is kept flat."""
    c, R, size = k.c, k.R, k.size
    ax, az, dirs = c, c + 3, ((1, 0), (-1, 0), (0, 1), (0, -1))
    layered_rim(k)
    roofed = []
    for (x, z), lv in list(k.h.items()):
        corner = min(x, size - 1 - x) < 3 and min(z, size - 1 - z) < 3
        if lv >= R and not corner and (x, z) not in columns and opened(x, z):
            k.h[(x, z)] = k.F
            roofed.append((x, z))
    inside = [cell for cell in k.h if _inside(k, *cell)]
    fight = {p for p in inside if math.hypot(p[0] - ax, p[1] - az) <= 3.7}
    for x, z in inside:
        _set(k, x, z, shape(ax, az) if (x, z) in fight else int(shape(x, z)))
    for way in ways:                                           # a climb: its crest cut through whatever it crosses, rubble falling steeply from its sides
        for x, z in inside:
            lv, off = _way(way, x, z)
            if (x, z) in fight or off > 1.9:
                continue
            if off <= 1.25:
                _set(k, x, z, lv)
                k.clear.add((x, z))
            elif (x, z) not in k.clear and k.h[(x, z)] < lv - int((off - 1.0) * 2.4):
                _set(k, x, z, lv - int((off - 1.0) * 2.4))
    landing, pads = _pads(k)
    _join(k, _floors(k, inside), ax, az, pads)
    for ex, p in landing.items():
        k.exit_level[ex] = k.h.get(p, k.F)
    for cell, floor, room in hollows:
        if k.h.get(cell, 0) >= floor + room + 1 and _inside(k, *cell) and cell not in k.clear and cell not in pads:
            k.holes += [(cell[0], layer, cell[1]) for layer in range(floor + 1, floor + room + 1)]
    for (x, z), lv in (decks or {}).items():
        if _inside(k, x, z) and (x, z) not in k.clear and (x, z) not in fight and k.h[(x, z)] <= lv - 6:
            thick = 2 + (k.hs("belly", x, z) % 3 == 0 and k.h[(x, z)] <= lv - 7)
            k.cubes += [(x, lv - i, z) for i in range(thick)]
    _bridges(k, inside, spans, set(k.clear))
    held = {(x, z) for x, _, z, *_ in k.cubes}
    for x, z in inside if lips else ():                        # the lips: a floor thrown a tile out over a far lower one, ragged
        for dx, dz in dirs:
            n = (x + dx, z + dz)
            if _inside(k, *n) and n not in fight and n not in k.clear and n not in held and n not in pads and k.h[(x, z)] - k.h[n] >= 6 and k.hs("lip", x // 2, z // 2) % 3:
                k.cubes.append((n[0], k.h[(x, z)], n[1]))
                held.add(n)
    _ceiling(k, roofed)
    _walls_and_strata(k, inside, ax, az, 7)
    cut = {q[:3] for q in k.holes}
    k.cubes = [q for q in k.cubes if q[:3] not in cut]         # the strata may not fill a hollow


def ring(k):
    """The Hollow Ring (after a handmade terrain piece: a gallery floor with a hole broken through it, on columns). A hall (4) lies under an upper
    floor (12) that rings it on three sides like a C; the middle fell in, over the fight, and the whole east side with it, where two winding climbs go
    up the rubble. A tall block (18) in the north-east over a hollow, a step (15) in the north-west."""
    c, F, size = k.c, k.F, k.size
    U = F + 8
    n = lambda x, z: 2 * _noise(k, x, z, 3.0, "ring") - 1
    hall = lambda x, z: x >= 5 and math.hypot((x - 12) / 8.4, (z - 13.5) / 7.2) < 1 + 0.07 * n(x, z)

    def shape(x, z):
        if 9 <= x <= 15 and z >= 18 or x >= 18 and 9 <= z <= 14 or hall(x, z):
            return F
        if x >= 17 and z <= 8:
            return F + 14
        if 15 <= x <= 16 and z <= 5 or x <= 6 and z <= 5:
            return F + 11
        return U
    posts = ((6, 12), (6, 17), (9, 9), (13, 9), (8, 20))
    decks = {}
    for x in range(size):
        for z in range(size):
            if hall(x, z) and not math.hypot((x - 12.4) / 5.0, (z - 15) / 4.5) < 1 + 0.1 * n(x, z) and not (x >= 15 and z >= 7) and (x, z) not in posts:
                decks[(x, z)] = U
    ways = [((19.6, 20, U), (18.3, 17, F + 5.5), (19, 13.5, F + 2), (17, 11.5, F)), ((13.6, 5.5, U), (16, 8, F + 5), (17.6, 11, F + 1.6), (16, 12, F)),
            ((15.3, 4.4, F + 11), (12.6, 4.2, F + 9), (11, 4.2, U)), ((17.4, 4.5, F + 14), (15.4, 4, F + 11.4)), ((9.3, 4, U), (6, 4, F + 11))]
    _compose(k, lambda x, z: U if (x, z) in posts else shape(x, z),
             lambda x, z: z >= size - 4 and 9 <= x <= 15 or x >= size - 4 and 8 <= z <= 14 or x < 4 and 8 <= z <= 14 or z < 4 and 9 <= x <= 14,
             columns={(12, size - 1), (12, size - 2), (12, size - 3), (0, 12), (1, 12), (2, 12)}, ways=ways, decks=decks,
             hollows=[((x, z), F, 5) for x in (18, 19, 20) for z in (7, 8)])


def mesa(k):
    """The Split Mesa (after handmade contour terrain, thin strata stacked high). A slot canyon (4) winds up from the fight to the north-east between the
    two halves of a layered mesa, the west one 17, the east one 14 over a hollow facing the fight; two bridges over the slot, sloping opposite ways.
    Round them the floors all differ: 12 in the north, 10 in the west, 8 south-west, 11 east, 7 south-east."""
    c, F, size = k.c, k.F, k.size
    path = [(x, z, 0) for x, z in ((10.6, 14), (10.6, 11), (13.2, 8), (16.2, 4.8), (18, -1))]
    n = lambda x, z: 2 * _noise(k, x, z, 3.0, "mesa") - 1

    def west(x, z):                                            # which side of the slot
        return x < next((x1 + (x0 - x1) * (z - z1) / (z0 - z1) for (x0, z0, _), (x1, z1, _) in zip(path, path[1:]) if z1 <= z <= z0), 10.6)

    def shape(x, z):
        if _way(path, x, z)[1] <= 2.3 + 0.4 * n(x, z):
            return F
        if z >= 14.5 + 0.7 * n(x, z):                          # the front: the fight's ground between two low shelves
            return F + 4 if x <= 7.2 + 0.8 * n(x, z) else F + 3 if x >= 17 + 0.8 * n(x, z) else F
        if west(x, z):
            if math.hypot((x - 7.8) / 2.9, (z - 7.4) / 3.0) < 1 + 0.15 * n(x, z):
                return F + 13
            return F + 8 if z <= 8.5 else F + 6 if x <= 7.4 else F
        if x >= 19 or z <= 4:
            return F + 7
        return F + 10 if z <= 12 + 0.6 * n(x, z) else F
    ways = [((9.8, 20, F), (7, 18.6, F + 2.5), (5, 16.8, F + 4)), ((4.6, 15.6, F + 4), (4.6, 13.2, F + 6)), ((4.6, 10.8, F + 6), (4.4, 8.4, F + 8)),
            ((4.4, 6, F + 8), (5.6, 4.2, F + 10), (7.8, 4.8, F + 12), (8, 6.6, F + 13)), ((14.6, 20.4, F), (17.6, 19.4, F + 3)),
            ((20, 17, F + 3), (20.3, 12.6, F + 7)), ((20.2, 10.4, F + 7), (18.4, 8, F + 9.4), (16.8, 9.4, F + 10))]
    _compose(k, shape, lambda x, z: x < 4 and 9 <= z <= 14 or z < 4 and 13 <= x <= 19 or z >= size - 4 and 9 <= x <= 14 or x >= size - 4 and 10 <= z <= 18,
             columns={(size - 1 - i, 14) for i in (0, 1, 2)}, ways=ways,
             spans=[((9, 7.4, F + 13), (16.2, 9.4, F + 10), 0.4), ((11.6, 4, F + 8), (19.6, 6.4, F + 7), -0.3)],
             hollows=[((x, z), F, 5) for x in (14, 15, 16, 17) for z in (10, 11, 12)], lips=False)


def slabs(k):
    """The Fallen Slabs (after photographs of collapsed chambers). Three huge slabs of the roof came down round the fight and lie tilted, a pinwheel:
    each climbs away from its low end, under the thrown-out high end of the one before, on a slant across the grid so no edge of it runs straight. The
    fight lies in the pit between them (4), open to the south."""
    c, F, size = k.c, k.F, k.size
    n = lambda x, z: 2 * _noise(k, x, z, 3.0, "slab") - 1
    grain = lambda x, z: 0.5 * (2 * _noise(k, x, z, 4.0, "grain") - 1)

    def shape(x, z):
        if x <= 7.5 + 0.8 * n(x, z):                           # west, rising north, its outer edge higher than its inner one
            return F + 1.6 + max(0.0, 0.46 * (20 - z) + 0.28 * (7 - x) + grain(x, z))
        if z <= 7.6 + 0.8 * n(x, z):                           # north, rising east
            return F + 4.4 + max(0.0, 0.5 * (x - 8) + 0.3 * (7 - z) + grain(x, z))
        if x >= 16.7 + 0.8 * n(x, z):                          # east, rising south
            return F + 3.4 + max(0.0, 0.46 * (z - 8) + 0.28 * (x - 17) + grain(x, z))
        return F
    ways = [((9.8, 18.9, F), (6.9, 18.2, F + 2.4)), ((10, 11, F), (9.6, 8.6, F + 2.4), (9.3, 6, F + 5)), ((15.4, 11.3, F), (17.6, 10, F + 2.5), (19.4, 9, F + 4.4))]
    _compose(k, shape, lambda x, z: z >= size - 4 and 9 <= x <= 14 or x < 4 and 4 <= z <= 13 or z < 4 and 9 <= x <= 20 or x >= size - 4 and 9 <= z <= 19,
             columns={(i, 9) for i in (0, 1, 2)} | {(15, i) for i in (0, 1, 2)} | {(size - 1 - i, 15) for i in (0, 1, 2)}, ways=ways,
             spans=[((6, 5, F + 9.4), (15, 6, F + 9), 0.4), ((19, 6.5, F + 11), (19.2, 16.5, F + 8.4), 0.3), ((18.4, 20.8, F + 9.6), (6.5, 20.8, F + 1.6), 0.0)],
             hollows=[((x, z), F, 4) for x in (16, 17, 18) for z in (16, 17, 18)] + [((x, z), F, 4) for x in (14, 15, 16, 17) for z in (6, 7, 8)])


def well(k):
    """The Sinking Well (after a handmade tapering model, tier under tier round an opening). The whole cave is a shaft. The fight is at its foot (4); one
    broad ledge winds once round it, from the mouth in the south by the west, the north and the east up to 17, so every side stands at another height
    and the top hangs over the start. Under the high half an arcade is cut into the rock behind the fight; a bridge slopes across the shaft."""
    c, F, size = k.c, k.F, k.size
    wx, wz = 12.0, 13.0
    n = lambda x, z: 2 * _noise(k, x, z, 3.0, "well") - 1
    turn = lambda x, z: ((math.atan2(-(x - wx), z - wz)) / (2 * math.pi)) % 1   # from the south, by the west, the north and the east
    far = lambda x, z: math.hypot(x - wx, z - wz)
    ledge = lambda x, z: F + 14.6 * max(0.0, turn(x, z) - 0.03) / 0.93 + 0.35 * n(x, z)

    def shape(x, z):
        if far(x, z) <= 5.9 + 0.5 * n(x, z) or 10 <= x <= 15 and z >= 17:
            return F
        return max(F, min(F + 14, int(ledge(x, z))))
    hollows = [((x, z), F, 5) for x in range(size) for z in range(size)
               if 5.4 <= far(x, z) <= 7.7 and 0.5 <= turn(x, z) <= 0.93 and int(turn(x, z) * 40) % 4]
    _compose(k, shape, lambda x, z: z >= size - 4 and 9 <= x <= 15 or x < 4 and 7 <= z <= 14 or z < 4 and 8 <= x <= 16 or x >= size - 4 and 8 <= z <= 15,
             columns={(i, 10) for i in (0, 1, 2)} | {(12, i) for i in (0, 1, 2)} | {(size - 1 - i, 12) for i in (0, 1, 2)},
             spans=[((18.6, 10, F + 10.8), (5.2, 9.2, F + 5), -0.7)], hollows=hollows)


def cascade(k):
    """The Cascade (owner, 2026-12-02: miniboss 1's idea, shelves of stone through the whole cave, in a different composition). The shelves fall
    on a diagonal, highest at the back-left corner (F+14), the fight on the middle shelf (F+7) in front of the centre, the lowest floor a basin
    in the front-right corner (F). The front wall is gone, as in the waterfall cave, so the cascade is seen falling toward the camera."""
    c, F, R, size = k.c, k.F, k.R, k.size
    STEP, TIERS = 7, 3
    ax, az = c, c + 3
    layered_rim(k)
    for (x, z), lv in list(k.h.items()):                       # the open front
        if lv >= R and z >= size - 4 and min(x, size - 1 - x) >= 3:
            k.h[(x, z)] = F
    inside = [cell for cell in k.h if _inside(k, *cell)]
    dirs = ((1, 0), (-1, 0), (0, 1), (0, -1))
    fight = lambda x, z: math.hypot(x - ax, z - az) <= 4.2
    tier = {}
    for x, z in inside:                                         # falling from the back-left corner to the front-right, ragged by noise
        diag = ((size - 1 - x) + (size - 1 - z)) / (2 * (size - 1))
        t = 0.3 * _noise(k, x, z, 8.0, "cascade") + 1.6 * diag - 0.45
        tier[(x, z)] = 1 if fight(x, z) else max(0, min(TIERS - 1, int(t * TIERS)))
    for _ in range(3):                                          # broad shelves, not crumbs
        tier = {(x, z): 1 if fight(x, z) else max(set(v), key=v.count)
                for (x, z) in inside for v in [[tier[(x + a, z + b)] for a in range(-2, 3) for b in range(-2, 3) if (x + a, z + b) in tier]]}
    for x, z in inside:
        _set(k, x, z, F + STEP * tier[(x, z)])
    for x, z in inside:                                         # lips crumble a level, rock lies at the cliffs' feet
        if fight(x, z):
            continue
        drops = [k.h[(x, z)] - k.h[(x + dx, z + dz)] for dx, dz in dirs if _inside(k, x + dx, z + dz)]
        if drops and max(drops) >= STEP and k.hs("crumble", x, z) % 3 == 0:
            _set(k, x, z, k.h[(x, z)] - 1)
        elif drops and min(drops) <= -STEP and k.hs("scree", x, z) % 2 == 0:
            _set(k, x, z, k.h[(x, z)] + 1)
    landing, pads = _pads(k)
    _join(k, inside, ax, az, pads)
    for ex, p in landing.items():
        k.exit_level[ex] = k.h.get(p, F)
    for x, z in inside:                                         # each shelf thrown a tile out over the one below, a slab one layer thick
        top = k.h[(x, z)]
        for dx, dz in dirs:
            n = (x + dx, z + dz)
            if _inside(k, *n) and top - k.h[n] >= STEP and k.hs("lip", x, z) % 3:
                k.cubes.append((n[0], top, n[1]))
    _walls_and_strata(k, inside, ax, az, STEP)
