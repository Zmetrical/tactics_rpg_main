extends RefCounted
## Tunables for the overworld harness (overworld_debug.gd, overworld_cache.gd).
const PRINT_TIMING := true
## Whole-build budget the brief asks for (interactive speed), milliseconds.
const BUDGET_MS := 2500.0
## Key that cycles OverworldDebug.Layer in the view (wired in a later phase).
const LAYER_KEY := KEY_F3
## Maps kept in the static cache; oldest dropped first.
const CACHE_MAX := 2

## Step 3c debug keys, read by scripts/run/overworld/overworld_slice.gd (node SliceDebug under the terrain).
## SLICE_KEY toggles the cross-section; SLICE_PREV_KEY / SLICE_NEXT_KEY move the cut one cell row (Shift: one voxel row).
## PROPS_KEY hides / shows props: decor (roads, trees), mist, room markers, party token.
const SLICE_KEY := KEY_F7
const SLICE_PREV_KEY := KEY_BRACKETLEFT
const SLICE_NEXT_KEY := KEY_BRACKETRIGHT
const PROPS_KEY := KEY_F8
const SLICE_START_ON := false
const PROPS_START_HIDDEN := false

## Step 4a debug keys, read by scripts/run/overworld/overworld_sites_debug.gd (node SitesDebug under the terrain).
## SITES_KEY toggles the heatmap + chosen sites, SITES_TYPE_KEY cycles the heatmap through the site types (START .. BOSS).
const SITES_KEY := KEY_F9
const SITES_TYPE_KEY := KEY_F10
const SITES_START_ON := false
## Step 4c: the sites are always built when the map opens (they place and flatten the nodes); the debug view reuses that result. Unused otherwise.
const SITES_BUILD_ON_LOAD := true

## Step 5a debug key, read by scripts/run/overworld/overworld_paths_debug.gd (node PathsDebug under the terrain).
## PATHS_KEY toggles the routed paths coloured by class (ROAD / TRAIL; bridge, long rise, fallback marked) and prints the A* line of every edge.
const PATHS_KEY := KEY_F6
const PATHS_START_ON := false

## Castle debug key, read by scripts/run/overworld/overworld_castle_debug.gd (node CastleDebug under the terrain). CASTLE_KEY toggles the zone,
## wards by terrace layer, elite footprints, spines, ward stairs and ledge walks, and prints the castle lines and validator lines.
const CASTLE_KEY := KEY_F11
## C9 (v4.1) outer wall toggle: false = no outer wall, no outlying ruins, no wall routing (the castle itself is unchanged).
const CASTLE_OUTER_WALL := true
const CASTLE_START_ON := false
const CASTLE_DEBUG_LIFT := 0.06           # world units over the terrain top
const CASTLE_ZONE_COLOR := Color(0.5, 0.5, 0.5, 0.25)
const CASTLE_LAYER_COLORS: Array[Color] = [Color(0.9, 0.2, 0.2, 0.6), Color(1.0, 0.55, 0.1, 0.6), Color(1.0, 0.9, 0.2, 0.6), Color(0.3, 0.85, 0.3, 0.6)]   # summit, terrace 1 (highest) .. 3 (lowest)
const CASTLE_SITE_COLOR := Color(1.0, 1.0, 1.0, 0.85)
const CASTLE_SPINE_COLOR := Color(0.2, 0.9, 0.95, 0.75)
const CASTLE_STAIR_COLOR := Color(0.25, 0.4, 1.0, 0.75)
const CASTLE_LEDGE_COLOR := Color(0.7, 0.3, 0.9, 0.75)
## C3 heights mode (second press of CASTLE_KEY): zone height ramp foot .. summit, face segments.
const CASTLE_RAMP_LOW := Color(0.1, 0.15, 0.4, 0.6)
const CASTLE_RAMP_HIGH := Color(0.95, 0.95, 0.6, 0.6)
const CASTLE_FACE_COLOR := Color(1.0, 0.15, 0.15, 0.8)
## C9 v4.1 wall mode (third press of CASTLE_KEY).
const CASTLE_BAILEY_COLOR := Color(0.9, 0.9, 0.6, 0.18)
const CASTLE_WALL_COLOR := Color(0.55, 0.55, 0.6, 0.85)
const CASTLE_GAP_COLOR := Color(0.15, 0.15, 0.2, 0.6)
const CASTLE_DECOR_COLOR := Color(1.0, 0.6, 0.1, 0.85)
const CASTLE_OPENING_COLORS: Array[Color] = [Color(1.0, 0.2, 0.2, 0.9), Color(0.2, 0.6, 1.0, 0.9), Color(0.2, 0.9, 0.3, 0.9), Color(0.9, 0.3, 0.9, 0.9)]

## Rival AI debug overlay (rival spec v2 13.1, scripts/run/rival/rival_debug.gd): F12 cycles off -> every rival's goal ranking, plan, target,
## next-fight odds -> + rival 1 / 2 / 3's known spaces tinted on the board -> off. RIVAL_LOG prints every rival fight with its numbers.
const RIVAL_KEY := KEY_F12
const RIVAL_LOG := false
