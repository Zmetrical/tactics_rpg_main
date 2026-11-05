extends RefCounted
## Step 2c tunables: rivers, ponds, surface materials (scripts/world/overworld_water.gd). Distances are cells, heights are voxels.
## Costs are integers, one plain step = STEP_COST.
const WATER_SALT := 0x57A7E5

# --- rivers ---
const RIVERS_MIN := 1
const RIVERS_MAX := 2
const RIVER_MIN_LEN := 14             # a route shorter than this is dropped
const SOURCE_DIST_MIN := 2            # source cell: 4-way distance to the mesa it starts under
const SOURCE_DIST_MAX := 3
const SOURCE_DIST_RELAX := 6          # used when no cell fits the range above
const SOURCE_COAST_MIN := 4           # source is at least this far from the sea
const MESA_CLEAR := 2                 # river cells (path and width) are at least this far from every mesa
const RIVER_GAP := 3                  # a second river keeps this many cells from the first
const MOUTH_TRIES := 6                # rim cells tried per river, nearest to the valley ray first
const MOUTH_SPACING := 6              # tried rim cells are at least this far apart
const MOUTH_GAP := 12                 # a second mouth is at least this far from the first
const STEP_COST := 10
const MEANDER_AMP := 18               # extra cost 0..AMP from smooth noise: the river bends round the bumps
const MEANDER_FREQ := 0.08
const OFF_VALLEY_FROM := 6            # cells from the nearest mesa where the valley ends ...
const OFF_VALLEY_COST := 4            # ... extra cost per cell beyond, up to the cap
const OFF_VALLEY_CAP := 8
const UPHILL_COST := 12               # per voxel of rise into a higher cell (a gorge through a hill, only when needed)
const RIM_COST := 40                  # cost to enter a rim cell: the route does not skim along the coast
# Channel: depth below the bank steps 1 -> 2 -> 3 voxels down the river, width 1 -> 2 -> 3 cells, at seeded fractions of its length.
const DEPTH_MAX := 3
const DEPTH2_FROM_MIN := 0.30
const DEPTH2_FROM_MAX := 0.45
const DEPTH3_FROM_MIN := 0.62
const DEPTH3_FROM_MAX := 0.78
const WIDTH2_FROM_MIN := 0.25
const WIDTH2_FROM_MAX := 0.40
const WIDTH3_FROM_MIN := 0.60
const WIDTH3_FROM_MAX := 0.75

# --- ponds ---
const PONDS_MIN := 1
const PONDS_MAX := 3
const POND_TRIES := 400               # sampled centres
const POND_R_MIN := 2.0               # ellipse radii, cells
const POND_R_MAX := 4.0
const POND_WOBBLE := 0.30             # outline noise added to the squared radius ratio
const POND_NOISE_FREQ := 0.35
const POND_MIN_CELLS := 8
const POND_COAST_MIN := 5
const POND_MESA_CLEAR := 3
const POND_RIVER_CLEAR := 4
const POND_SPACING := 18.0
const POND_DEPTH_MIN := 1
const POND_DEPTH_MAX := 2
const POND_BASIN_BONUS := 10.0        # centre in a VILLAGE_BASIN or RIVER_VALLEY region

# --- surface materials ---
const CLIFF_DROP := 3                 # height step (voxels) that counts as a cliff face
const STONE_FREQ := 0.11
const STONE_FOOT_FROM := 0.42         # noise (0..1) from which a cliff-foot cell turns grey stone
const SCREE_FROM := 0.55              # noise from which a cell next to a stone foot cell joins it
const RUIN_FREQ := 0.07
const RUIN_STONE_FROM := 0.58         # noise from which a RUINED_HILL cell (not on a cliff edge) turns grey stone
## Cliff face colour (peach clay). Strata arrive in 3a, palette in 8a.
const CLAY_COLOR := Color("dba27e")

# --- debug: water only ---
const DEBUG_WATER := false
const DEBUG_RIVER_COLOR := Color("1f5fe0")
const DEBUG_POND_COLOR := Color("1fc0d8")
const DEBUG_LAND_COLOR := Color("5a5a5a")
const DEBUG_MESA_COLOR := Color("8a8a8a")
