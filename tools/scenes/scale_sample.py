"""The game-scale sample (owner 2026-12-31): today's cottage, stall, cart, well, crates and fence (west) beside the game-scale
pieces c_gs_* (east), with red posts a unit tall (c_sx_unit, 22) for scale. The rule: style_direction.md "Game scale for
props and buildings". Scratch scene, not a game slot. Run: python tools/scenes/scale_sample.py"""
from kinds_common import plan, make, house, fixed, path, PLANS



@plan("scale_sample", "lavender_grove", "landmark", "Scale Sample")
def scale_sample(H, name, s):
    for x in range(23):
        for z in range(21):
            H.h[(x, z)] = 6
    path(H, [(11, 20), (11, 19)], [6, 6])
    path(H, [(11, 0), (11, 1)], [6, 6])
    x = 3   # today, west
    house(H, "c_house_cot", x, 4, 0)
    for z in (7, 12, 15):
        fixed(H, "c_sx_unit", x + 2, z, 0)
    for model, dx, z in (("stall_bread", 0, 11), ("cart", 0, 14), ("well", -1, 17), ("f_crates", 1, 17)):
        fixed(H, "c_" + model, x + dx, z, 0)
        H.block.append((x + dx, z))
    for dx in (-1, 0, 1):
        fixed(H, "c_fence", x + dx, 19, 0)
    # designed at game scale, east, with room around each
    fixed(H, "c_gs_cottage", 16, 3, 0)
    H.block += [(x, z) for x in range(14, 19) for z in range(1, 6)]
    fixed(H, "c_sx_unit", 20, 5, 0)
    for model, cx, cz, ux, uz in (("stall", 10, 9, 13, 9), ("cart", 17, 10, 21, 10), ("well", 10, 15, 13, 15), ("crates", 17, 15, 20, 15)):
        fixed(H, "c_gs_" + model, cx, cz, 0)
        H.block.append((cx, cz))
        fixed(H, "c_sx_unit", ux, uz, 0)
    for fx in range(13, 21):
        fixed(H, "c_gs_fence", fx, 19, 0)
    H.arena = (10, 9)


if __name__ == "__main__":
    make("scale_sample")
