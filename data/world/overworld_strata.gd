extends RefCounted
## Step 3a tunables: cliff strata, grass lip, ledges + bushes (scripts/world/overworld_voxel_terrain.gd). Heights / depths are voxels.
## Palette colours arrive in 8a; until then tones derive from WaterStyle.CLAY_COLOR (dba27e).
const STRATA_SALT := 0x57A7A3
const LEDGE_SALT := 0x1ED6E5

# --- toggles (debug: false = step 2c look) ---
const STRATA_ENABLED := true          # banded cliff faces + grass lip row on cliffs / rim
const LEDGES_ENABLED := true          # small ledges with bushes on cliff faces

# --- strata: bands by ABSOLUTE voxel height, 3 close tones, never the same tone twice in a row ---
const TONES: Array[Color] = [Color("e3ad8a"), Color("dba27e"), Color("cf9672")]
const BAND_MIN := 2
const BAND_MAX := 4
const WOBBLE_VOX := 1.5               # band edge shifts by round(noise * this) voxels per column
const WOBBLE_FREQ := 0.11             # noise frequency per voxel

# --- grass lip: top voxel row of every cliff / rim face ---
const LIP_LIGHTEN := 0.12             # Style.grass_top_color() lightened by this

# --- ledges: one per cell at most, on a face with a land (or sea) drop, never over water ---
const LEDGE_CHANCE := 0.22            # per eligible cell face
const LEDGE_MIN_DROP := 8             # face drop (voxels) needed
const LEDGE_DEPTH := 2                # voxels out from the wall
const LEDGE_MIN_ABOVE_FOOT := 3       # ledge top at least this far above the foot ...
const LEDGE_MIN_BELOW_TOP := 4        # ... and this far below the cliff top
const BUSH_CHANCE := 0.45             # per back-row ledge column
const BUSH_COLOR := Color("3f8f58")
