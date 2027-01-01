"""Castle rooms remade as one castle on a great crag (owner 2027-01-01: "start with castle biome remaking it", direction approved
"yes"). Pale cut stone, towering walls, the lords' war in its breaches, the orcs inside. Built as showcase/<name> until a blockout is
approved, then slotted over castle/<kind>_<n>. Run: python tools/scenes/castle_kinds.py [name...]"""
import sys

from kinds_common import plan, make, zones, box, gs_all, hung, FR, PLANS, Blocks, M

import straight_roads as SR  # noqa: E402

R = "castle"

FR.SIZES["castle_gate_great"] = (26, 26)


@plan("castle_gate_great", R, "castle_gate", "The Great Gate", "dawn")
def great_gate(H, name, s):
    """The Great Gate (references: a drum-tower gatehouse with banners, a castle on a dark crag with climbing stairs, a breached
    curtain wall). The siege camp lies at the crag foot in the south; the road climbs the east flank, doubles back west along the
    terrace under the curtain wall, where the towers command every step, and turns east across the forecourt to the shut Sigil gate
    between two drum towers. The lords' failed siege left the outer wall breached in the west: a rubble slope climbs through the gap
    to the terrace, the second way up. Tiers: the camp (6), the crag face (11), the terrace (15), the forecourt (18), the walls (26),
    the towers (30)."""
    def rule(x, z):
        if z <= 2:
            return 24                                                 # the inner ward's mass behind the wall
        if z <= 5:
            return 26                                                 # the curtain wall
        if z <= 9:
            return 18
        if z <= 13:
            return 15
        if z <= 18:
            return 11
        return 6
    zones(H, name, rule, 0.9)                                         # terrace and crag edges bitten, never ruler-straight
    for c in H.h:                                                     # but the masonry keeps its lines
        exact = rule(*c)
        if exact >= 22 or c[1] <= 5 or H.h[c] >= 22:
            H.h[c] = exact
    # the crag the castle stands on, showing at both flanks: natural rock in broken shoulders that step down towards the map's middle
    # and fall away southwards to the camp, grass and pines on its ledges; masonry only where the flank walls ride its crest
    crag = set()
    for z in range(6, 26):
        for side, edge, lim in (("w", 0, 3 if z >= 12 else 4), ("e", 25, 4)):
            width = min(lim, 2 + (M.hsh(name, "cw" + side, z // 2) % 3))
            top = 24 - max(0, z - 8) * 0.9
            for d in range(width):
                x = edge + d if side == "w" else edge - d
                if side == "e" and z >= 20 and d >= 2:
                    continue
                lv = round(top - d * 3 - M.hsh(name, "cj", x, z) % 3)
                if lv > H.h.get((x, z), 0):
                    H.h[(x, z)] = lv
                    crag.add((x, z))
    flank, flank_towers = [], []
    for xs, (tx, tz) in (((0, 1), (2, 11)), ((24, 25), (24, 11))):   # the curtain rides down each crest, two tiles thick, to a flank tower
        for z in range(6, 10):
            for x in xs:
                H.h[(x, z)] = 28 - (z - 6) // 2
                flank.append((x, z))
        for c in box(tx - 2, tz - 2, tx + 2, tz + 2):
            if c in H.h and (c[0] - tx) ** 2 + (c[1] - tz) ** 2 <= 5:
                H.h[c] = 30
                flank.append(c)
        for z in range(14, 20):                                       # and on down the crag, stepping with it, to the camp
            for x in xs:
                H.h[(x, z)] = 26 - (z - 14) * 2
                flank.append((x, z))
        flank_towers.append((tx, tz))
    towers = [c for cx in (9, 17) for c in box(cx - 2, 3, cx + 2, 7) if (c[0] - cx) ** 2 + (c[1] - 5) ** 2 <= 5]
    for c in towers:                                                  # the drum towers stand on the forecourt: the model draws them
        H.h[c] = 18
    for c in box(0, 19, 9, 20):                                       # the outer curtain at the crag foot, breached at x 3-4
        if c[0] not in (3, 4):
            H.h[c] = 12
    FR.path(H, [(13, 25), (13, 22), (20, 20), (20, 12), (6, 12), (6, 9), (13, 9), (13, 0)], [6, 6, 7, 14, 17, 18, 18, 18])
    SR.stair(H, (4, 22), (4, 13))                                     # the rubble slope through the breach
    masonry = [c for c in H.h if (c[1] <= 5 and H.h[c] >= 22) or (H.h[c] == 12 and c[1] in (19, 20))] + flank
    for c in masonry:
        H.skin[c] = Blocks.STONE                                      # walls and the outer curtain read as cut stone; the crag stays rock
    H.block += masonry + [c for c in crag if c not in masonry]
    for c in sorted(crag - set(flank)):                               # pines rooted in the crag's ledges
        if M.hsh(name, "pn", *c) % 4 == 0:
            H.props.append((("cliff_pine", "cliff_pine", "c_tree_young")[M.hsh(name, "pm", *c) % 3], c[0], c[1], M.hsh(name, "py", *c) % 4))
    for tx, tz in flank_towers:
        H.fixed.append(("c_rw_cone5", tx, tz, 30, 0))
    for c in flank:                                                   # battlements on the flank walls' inner lip, facing the terrace
        if H.h[c] < 30 and c[0] in (1, 24):
            H.fixed.append(("c_rw_merlons", c[0], c[1], H.h[c], 1 if c[0] == 1 else 3))
    H.fixed.append(("c_cg_gate", 13, 5, 18, 0))
    for x in range(26):                                               # battlements along the curtain's south lip, either side of the gate
        if (x, 5) not in towers and x not in (12, 13, 14) and H.h.get((x, 5)) == 26:
            H.fixed.append(("c_rw_merlons", x, 5, 26, 2))
        if (x, 3) not in towers and x not in (12, 13, 14) and H.h.get((x, 3)) == 26:
            H.fixed.append(("c_rw_merlons", x, 3, 26, 0))             # and its north lip, over the inner ward, for the other cameras
        if x not in (12, 13, 14) and H.h.get((x, 0)) == 24:
            H.fixed.append(("c_rw_merlons", x, 0, 24, 0))
    for x in range(10):                                               # the outer curtain broken down towards the breach
        if (x, 19) in H.h and H.h[(x, 19)] == 12 and x not in (2, 5):
            H.fixed.append(("c_rw_merlons", x, 19, 12, 2))
    for c in ((2, 20), (5, 20), (5, 19), (2, 19)):                   # the breach's ragged ends
        H.h[c] = 9
    H.fixed += [("broken_wall_mid", 2, 19, 9, 0), ("broken_wall_low", 5, 19, 9, 0)]
    for c in box(5, 21, 23, 25):                                      # the camp's trodden earth
        if c in H.h and c not in H.way and H.h[c] == 6:
            H.skin[c] = Blocks.DRY
    # the lords' failed siege: the burnt ram left at the gate, ladders still against the wall, the camp at the crag foot, its dead
    gs_all(H, [
        ("c_ram", 17, 8, 0, 18), ("c_ladder_lean", 4, 6, 0, 18), ("c_ladder_lean", 21, 6, 0, 18), ("c_ladder_lean", 8, 18, 0, 11),
        ("c_gs_cart", 8, 23, 1, 6), ("c_gq_tent", 18, 23, 2, 6), ("c_gq_tent", 22, 21, 3, 6),
        ("c_gs_mantlet", 11, 19, 0, 6), ("c_gs_mantlet", 16, 19, 0, 6), ("c_gs_fallenarms", 16, 24, 0, 6),
        ("c_gs_weaponrack", 22, 24, 3, 6), ("c_gs_brazier", 16, 22, 0, 6),
    ])
    hung(H, [("c_grave", 6, 24, 0), ("c_grave", 7, 25, 0), ("c_grave", 5, 25, 0), ("c_bh_ash_a", 15, 10, 0), ("c_bh_ash_b", 18, 14, 1), ("c_bh_ash_c", 10, 15, 2), ("c_bh_ash_a", 14, 16, 1)])
    gs_all(H, [("c_gs_fallenarms", 11, 14, 1, None), ("c_gs_mantlet", 16, 15, 0, None), ("c_grave", 9, 16, 0, None)])   # where the assault broke on the terrace
    H.boulders = True                                                 # fallen masonry on the crag band
    land = {c for c in H.h if FR.free(H, c)}
    FR.grove(H, name, {c for c in land if H.h[c] == 6 and (c[0] <= 1 or c[0] >= 24)}, 2, ("cliff_pine", "cliff_pine", "c_tree_young"), "cp")   # pines on the camp's flanks
    SR.tufts(H, name, {c for c in land if H.h[c] in (11, 15, 18) and any(H.h.get((c[0] + dx, c[1] + dz), 0) < H.h[c] for dx, dz in FR.NB)}, 3, "ct", ("c_wf_ferns", "c_fern"))   # ferns on the terrace lips
    H.pine_keep = 10 ** 6                                             # blockout: no planting yet (keeps 1 tree in 10^6)
    H.tidy = True
    H.arena = (10, 23)


if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(PLANS)):
        make(n)
