"""Room kinds (junction, campfire, shop, rival camp) for every region, built on the village pipeline (owner 2026-12-31: towns
like the village scenes, the camps as landmarks). A plan gets (H, name, s) as in field_rooms; make() lays it in its region."""
import os

import field_rooms as FR
import straight_roads as SR
import hill_mouths as HM
import mountain_scenes as MS
from mountain_scenes import S, M, Blocks

PLANS = {}
ALL, NB = FR.ALL, FR.NB
free, fixed, grove, crops, nz, path, merge = FR.free, FR.fixed, FR.grove, FR.crops, FR.nz, FR.path, FR.merge
stair, block_rect, on, tufts = SR.stair, SR.block_rect, SR.on, SR.tufts


def plan(name, region, kind, title, mood="noon"):
    def wrap(f):
        PLANS[name] = (f, region, kind, title, mood)
        return f
    return wrap


def make(name):
    """field_rooms.make, for any region."""
    f, region, kind, title, mood = PLANS[name]
    m = S.Map(name, FR.WX, region, kind, title, mood)
    s = m.s
    s.d = FR.D
    s.h = {}
    s.exits = {side + "1": M.side_cells(s, side, FR.WX // 2) for side in ("N", "S")}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    H = SR.new_plan(4)
    H.walk, H.fixed, H.verge = set(), [], set()
    f(H, name, s)
    for c in s.reserved:
        assert c in H.way or c in H.verge, "%s: exit cell %s off the road" % (name, c)
    H.props = [p for p in H.props if FR.keep_edge(name, p)]
    SR.climb(H)
    SR.drape(H, name)
    SR.bare_faces(H.h, H.skin, H.way | H.verge, earth=getattr(H, "earth", ()))
    H.tree_every, H.tree_top, H.pine_keep = 10 ** 6, 40, getattr(H, "pine_keep", 3)
    H.vines, H.boulders = False, getattr(H, "boulders", True)
    HM.build(m, s, name, H)
    for model, x, z, lv, yaw in H.fixed:
        MS._at(s, model, x, z, lv, yaw)
    MS.solid(s, [c for c in H.block if c in s.h])
    for low, high, *deck in getattr(H, "ladders", []):
        model = "c_lad_%d_%d" % (s.h[low], deck[0] if deck else s.h[high])
        assert os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../art/kit/props/map/%s.gltf" % model)), "no ladder model " + model
        yaw = {(0, -1): 0, (-1, 0): 1, (0, 1): 2, (1, 0): 3}[(high[0] - low[0], high[1] - low[1])]
        MS.S_hang(s, model, *low, yaw)
        s.ladders.append((low, (high[0] + 1000, high[1]) if deck else high))
        s.taken.add(low)
    for c in getattr(H, "reeds", []):
        if c in s.h and c not in s.taken and c not in s.road:
            m.put("reeds_01", *c)
    S.scatter_cover(s, grass_share=0.18, stone_share=0.04)
    m.finish(H.arena, arena_r=3, planting=False)


def zones(H, name, rule, wobble=1.5):
    """Terrain from rule(x, z) -> level, its outlines bitten by noise so no terrace edge runs ruler-straight."""
    for x, z in ALL:
        H.h[(x, z)] = rule(x + wobble * nz(name, "xb", x, z), z + wobble * nz(name, "zb", x, z))
    H.h = merge(H.h, set())


def level(H, cells, lv, skin=None):
    """Level `cells` (off the road) to `lv`, with an optional top."""
    for c in cells:
        if c in H.h and c not in H.way and c not in H.verge:
            H.h[c] = lv
            if skin is not None:
                H.skin[c] = skin


def box(x0, z0, x1, z1):
    return [(x, z) for x in range(x0, x1 + 1) for z in range(z0, z1 + 1)]


def house(H, model, x, z, yaw=0, base=3):
    """A village house on a levelled 3 x 3 plot."""
    lv = H.h[(x, z)]
    for c in ((x + dx, z + dz) for dx in (-1, 0, 1) for dz in (-1, 0, 1)):
        if c in H.h and c not in H.way and c not in H.verge:
            H.h[c] = lv
            H.block.append(c)
    on(H, model, x, z, lv, base, yaw)


def piece(H, model, x, z, r=1, yaw=0, lv=None, rz=None):
    """A model standing on the ground (zero = its plot's top) on a levelled plot, blocking (2r+1) x (2rz+1)."""
    rz = r if rz is None else rz
    lv = H.h[(x, z)] if lv is None else lv
    for c in box(x - r, z - rz, x + r, z + rz):
        if c in H.h and c not in H.way and c not in H.verge:
            H.h[c] = lv
            H.block.append(c)
    H.fixed.append((model, x, z, lv, yaw))


def wares(H, items):
    for model, x, z, yaw in items:
        if free(H, (x, z)):
            H.props.append((model, x, z, yaw))


def hung(H, items):
    """Decor that blocks nothing (bunting, banners) at the ground of its tile."""
    for model, x, z, yaw in items:
        if (x, z) in H.h:
            H.fixed.append((model, x, z, H.h[(x, z)], yaw))


def wall_ring(H, cells, lv, gaps=()):
    """A stone wall walk at `lv` over `cells`, broken at `gaps`."""
    for c in cells:
        if c in H.h and c not in H.way and c not in H.verge and c not in gaps:
            H.h[c] = lv
            H.skin[c] = Blocks.STONE
    H.earth = getattr(H, "earth", set()) | {c for c in cells if c in H.h}


def stakes(H, cells, inside):
    """Sharpened stakes along `cells`, points out, away from the `inside` cells."""
    for c in sorted(cells):
        if not free(H, c):
            continue
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            if (c[0] + dx, c[1] + dz) not in inside:
                fixed(H, "c_cw_stakes", *c, yaw)
                break


def finish_town(H, name, trees, hills=(), crop_cells=(), tuft=("c_flowers_a", "c_flowers_b", "c_fern", "c_wf_ferns"), every=3):
    """The town's planting: trees on the high ground, crops in the low plots, flowers and ferns everywhere else."""
    land = {c for c in H.h if free(H, c)}
    grove(H, name, {c for c in land if c in set(hills)}, every, trees, "tw")
    crops(H, name, {c for c in land if c in set(crop_cells)})
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", tuft)
