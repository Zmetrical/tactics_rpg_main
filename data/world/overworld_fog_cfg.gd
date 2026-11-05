extends RefCounted
## Fog of war + road segments (docs/archive/overworld/overworld_fog_roads.md). Presentation only: roads, path cells, voxels and hashes never change, RunMap
## reachability never changes. Tunables ONLY here. Distances are path cells (1 cell = 1 world unit = 4 voxel columns) x SPACING_SCALE
## unless the name says otherwise; times in seconds. Both toggles off = the map exactly as before.

const SPACING_SCALE := 1.0

const FOG_ENABLED := true
const ROAD_SEGMENTS_ENABLED := false   # owner: no studs on the roads; the fog still opens point by point along them

# --- segment points (scripts/world/overworld_road_segments.gd) ---------------------------------------------------------------
const SEG_SPACING := 4.5 * SPACING_SCALE      # even spacing of the dots on a straight run (dice board: every SPACE dot is a board space; was 6.0)
const SEG_MIN_GAP := 2.0                      # a spacing dot closer than this to a fixed dot is dropped; two turns closer merge (was 3.0)
const SEG_TURN_MIN_DEG := 30.0                # direction change of the simplified polyline that counts as a turn
const SEG_SIMPLIFY_EPS := 1.5                 # Ramer-Douglas-Peucker epsilon: staircase jogs on a diagonal vanish

# --- markers (scripts/world/overworld_road_markers.gd) -----------------------------------------------------------------------
const MARKER_RADIUS := 0.375                  # 3 x 3 voxels
const MARKER_HEIGHT := 0.25                   # 1 voxel
const MARKER_FIXED_SCALE := 1.15              # TURN / forced dots are this much wider
const MARKER_STAIR_RADIUS := 0.25             # a dot on a stair cell covers the 2 centre voxels only (sits on one step)
const MARKER_SIDES := 8
const MARKER_SPACE_COLOR := Color("#e9dfc4")
const MARKER_FIXED_COLOR := Color("#c99a5b")
const MARKER_POP_TIME := 0.15                 # scale 0 -> 1.2 -> 1.0
const MARKER_POP_OVERSHOOT := 1.2
const DUST_AMOUNT := 6
const DUST_LIFETIME := 0.35
const DUST_COLOR := Color(0.92, 0.88, 0.78, 0.8)
const SEG_DEBUG_KEY := KEY_F5                 # debug: dots coloured by kind (TURN red, forced blue, SPACE white) + simplified polylines
const SEG_DEBUG_COLORS := {"TURN": Color("#e03030"), "FORCED": Color("#3060e0"), "SPACE": Color("#ffffff")}

# --- fog (scripts/world/overworld_fog.gd, shaders/overworld_fog.gdshader) ----------------------------------------------------
const FOG_CELL := 2                           # voxel columns per mask pixel (2 = half a cell)
const FOG_NODE_RADIUS := 14.0 * SPACING_SCALE
const FOG_SEG_RADIUS := 7.0 * SPACING_SCALE
const FOG_ROAD_PAD := 3.0                     # the cells of a revealed segment, widened by this
const FOG_SOFT := 2.5                         # soft edge width of every disc
const FOG_REVEAL_TIME := 0.55                 # a disc grows from 0 to full in this long
const FOG_TOP_BELOW_LAYER3 := 0.5             # cloud top this far below the castle's highest terrace (pack Layer 3) floor: summit + spires poke through
const FOG_TOP_NO_CASTLE := 0.85               # no castle: cloud top at this share of the highest land
const FOG_CAMERA_CLEAR := 2.0                # the cloud plane stays at least this far below the camera
const FOG_THICK := 3.0                        # fog thins out over the last this-many units below the cloud top
const FOG_MAX_ALPHA := 0.9                    # fogged land still shows a faint silhouette (10%)
const FOG_PLANE_MARGIN := 24.0                # the cloud plane reaches this far past the terrain grid (cloud sea), fading out at its border
const FOG_CLOUD_COLOR := Color("#f4f6fa")
const FOG_SHADE_COLOR := Color("#aebbd2")
const FOG_NOISE_SCALE := 0.07
const FOG_WIND := Vector2(0.6, 0.25)
const FOG_MARCH_STEPS := 24

# --- reveal sequence (run_map_view) ----------------------------------------------------------------------------------------
const SEG_REVEAL_STEP := 0.18                # seconds per point
const FOG_REVEAL_SEQUENTIAL := false          # false: a fork's roads unfold together
const FOG_CAMERA_FOLLOW := true
const FOG_CAMERA_STEP := 0.35                # camera glide per followed point
const NODE_FADE_TIME := 0.4                   # label fade-in of a revealed node
