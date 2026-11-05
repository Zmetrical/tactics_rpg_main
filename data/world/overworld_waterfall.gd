extends RefCounted
## Step 3c tunables: waterfalls (scripts/world/overworld_waterfall.gd). Distances are voxels unless noted.
## Colours are placeholders until 8a (overworld_palette.gd).
const SALT := 0x3A7FA11

# --- toggle (debug: false = no waterfalls, rivers stop at the rim like 3b) ---
const WATERFALLS_ENABLED := true

# --- sheet: a thin voxel column on the rim face, as wide as the river where it leaves the island ---
const FALL_THICK_VOX := 1             # voxels out from the rim face (must be <= voxels per cell)
const FALL_MAX_VOX := 8               # widest sheet; a wider river end is trimmed, centred
const FALL_RUN_MAX_CELLS := 2         # river cells taken on each side of the mouth cell
const FALL_MIN_VOX := 4               # a sheet shorter than this is dropped
const TAIL_MIN := 3                   # sheet hangs this many voxels below the lowest rim floor ...
const TAIL_MAX := 8                   # ... up to this many (seeded per river)
const TAIL_JITTER := 2                # per column: up to this many extra voxels down, ragged end

# --- foam pile at the end of the sheet ---
const FOAM_SPREAD := 1                # voxels beside the sheet
const FOAM_OUT := 2                   # voxels outward from the sheet row (rows 0 .. FOAM_OUT)
const FOAM_H_MAX := 3                 # pile height in the middle, falls by 1 per voxel away from the sheet
const FOAM_JITTER_PCT := 25           # % of pile columns that are one voxel lower
const SPRAY_MAX := 6                  # loose foam voxels per sheet, above and around the pile
const SPRAY_CHANCE := 0.18            # per free column around the pile
const SPRAY_RISE_MAX := 4             # voxels above the pile top

# --- colours: sheet = light blue, 3 tones in flow streaks; foam = near white, 2 tones ---
const FALL_TONES: Array[Color] = [Color("a6dcf3"), Color("8ec9ea"), Color("c2e9f8")]
const FALL_STREAK_PCT := 38           # % of columns drawn in the lighter / darker streak tone
const FALL_STREAK_PERIOD := 5         # voxels: streak tones step down the sheet with this period
const FOAM_TONES: Array[Color] = [Color("f6fcff"), Color("d8ecf5")]
