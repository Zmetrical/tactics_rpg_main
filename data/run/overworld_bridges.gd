extends RefCounted
## Step 5c-1 tunables: bridges and fords (scripts/run/overworld_bridges.gd). Heights and widths are voxels (VOXEL_SIZE 0.25, one cell = 4 voxels).
## A run of KIND_BRIDGE cells of a ROAD becomes a wooden bridge: a PLANK deck one voxel thick, level at the higher bank floor, with a railing
## along both outer edges. The same run on a TRAIL becomes a ford: FORD stepping stones one voxel above the water. The deck is level; the
## 1-voxel-per-step rule of the stairs does not apply across it (banks differ by at most Paths.BRIDGE_MAX_DH).

## --- Bridge (road) ---------------------------------------------------------------------------------------------------------
const RAIL_HEIGHT := 1                 # voxels above the deck floor: a solid rail along each outer column
const POST_HEIGHT := 2                 # voxels above the deck floor: a post every POST_EVERY voxels along the span
const POST_EVERY := 4
const POST_INSET := 0                  # 0 = rail and posts on the outermost deck column
## A bridge is not allowed to lie lower than this many voxels above the water surface under it (deck floor - water top).
const MIN_CLEARANCE := 1

## --- Ford (trail) ----------------------------------------------------------------------------------------------------------
## Stones are STONE_SIZE x STONE_SIZE voxel squares, one per STONE_PITCH voxels along the crossing, centred on the path, one voxel above the
## water surface. The bank voxel next to the first / last stone is the path itself.
const STONE_SIZE := 2
const STONE_PITCH := 3
const STONE_RISE := 1                  # voxels above the water surface

## --- Colours (lit per face in OverworldVoxelTerrain) -----------------------------------------------------------------------
const PLANK_TOP_COLOR := Color("b0804c")
const PLANK_ALT_COLOR := Color("a07242")     # speckle, ALT_PCT of the columns
const PLANK_SIDE_COLOR := Color("7a5430")
const RAIL_COLOR := Color("8a6038")
const FORD_COLORS: Array[Color] = [Color("a4a6b0"), Color("8c90a0")]
const ALT_PCT := 22
const SALT := 0x42524447
## Debug overlay colours (scripts/run/overworld/overworld_paths_debug.gd, bridge layer).
const DEBUG_BRIDGE_COLOR := Color(1.0, 1.0, 1.0, 0.9)
const DEBUG_FORD_COLOR := Color(0.2, 1.0, 0.4, 0.9)
