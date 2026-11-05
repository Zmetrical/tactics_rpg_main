extends RefCounted
## Step 4c tunables: flattening of the chosen sites (scripts/world/overworld_flatten.gd). Heights are voxels, cells are terrain cells.
## Cells of a footprint all take one height (cut / fill). A ring of APRON_CELLS cells around it is clamped to within APRON_STEP voxels
## of that height, so the ground reaches the platform in steps of at most 1-2 voxels. Where a cell was cut by more than WALL_MIN_CUT
## voxels, the faces of higher neighbours onto it are drawn as stone retaining wall (WALL_COLORS, two courses).
const APRON_CELLS := 1                 # must not exceed RING_CLEAR in data/world/overworld_sites.gd: that ring is guaranteed dry land
const APRON_STEP := 2                  # voxels the apron may differ from the flat height
const WALL_MIN_CUT := 1                # a cell cut by more than this is a wall cell
const MIN_FLAT := 1                    # lowest flat height (voxels): never at or under the sea plane
const CLIFF_DROP := 3                  # voxels; a footprint side is a cliff side when its outer ring is at least this much lower (or sea)
const SIDE_FRAC_NUM := 3               # a side is a cliff side when SIDE_FRAC_NUM / SIDE_FRAC_DEN of its ring cells drop
const SIDE_FRAC_DEN := 4
## Retaining wall face colours (lit per face by the voxel terrain). Courses alternate every WALL_COURSE_VOX voxels of height.
const WALL_COLORS: Array[Color] = [Color("9a9a9f"), Color("85858c")]
const WALL_COURSE_VOX := 2
