"""Review sheet for the game-scale props (owner 2026-12-31): one batch of c_gs_* pieces in a 3 x 3 grid, each with a red
post a unit tall (22) beside it. Scratch scene, not a game slot. Run: python tools/scenes/gs_batch.py <batch>"""
import sys
from kinds_common import plan, make, fixed, path

BATCHES = {
    "1": ("stall_cloth", "washing", "hives", "arbour", "logs", "rick", "bales", "tub", "sheaves"),
    "2": ("tent", "spit", "hides", "brazier", "mantlet", "stakes", "chevfrise", "weaponrack", "forge"),
    "3": ("winch", "minelamp", "ore", "blocks", "stump", "fallenarms", "shrine", "graves", "bell"),
    "3b": ("lantern", "coffin", "wheels", "signpost", "bench", "casks", "bunting", "antlers"),
    "h": ("cottage", "house_shop", "house_low", "house_tall", "house_back", "house_smith", "church"),
    "4": ("counter", "shelf_bottles", "shelf_goods", "table", "bed", "chest", "hearth", "sacks", "anvil"),
}
BATCH = sys.argv[1] if len(sys.argv) > 1 else "1"


@plan("gs_batch", "lavender_grove", "landmark", "Game-scale props")
def gs_batch(H, name, s):
    for x in range(23):
        for z in range(21):
            H.h[(x, z)] = 6
    path(H, [(11, 20), (11, 19)], [6, 6])
    path(H, [(11, 0), (11, 1)], [6, 6])
    for i, model in enumerate(BATCHES[BATCH]):
        x, z = ((3, 11, 18) if BATCH == "h" else (4, 11, 18))[i % 3], (4, 10, 16)[i // 3]
        fixed(H, "c_gs_" + model, x, z, 0)
        H.block.append((x, z))
        fixed(H, "c_sx_unit", x + 3, z + 1, 0)
    H.arena = (11, 13)


if __name__ == "__main__":
    make("gs_batch")
