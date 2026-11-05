extends RefCounted
## Step 7c tunables: cheap animation of the overworld (scripts/world/overworld_anim.gd, shaders/overworld_voxel_anim.gdshader,
## shaders/overworld_smoke.gdshader, scripts/world/map_furniture.gd for the mist). Distances are world units (1 unit = 4 voxels), times are seconds.
## Nothing here changes geometry or the voxel hash: water, waterfall and foam are animated in the chunk shader only.

# --- toggle ---
const ENABLED := true                 # false = everything starts frozen (water, waterfalls) and no smoke is built
const KEY := KEY_F1                   # debug: animation on / off, prints the draw calls of the last frame
const REPORT_ON_START := true         # after the map opens: measure draw calls with animation on and off, print both
const REPORT_FRAMES := 3              # frames to wait before each measurement

# --- water shimmer (WATER top faces): slow diagonal bands in 3 brightness steps + short white glints on single voxels ---
const WAVE_SPEED := 1.4               # radians per second
const WAVE_AMP := 0.07                # +- brightness of the bands
const SPARKLE_RATE := 3.0             # glint cells are re-rolled this many times per second
const SPARKLE_DENSITY := 0.03         # share of water voxels lit at one time
const SPARKLE_MIX := 0.5              # how far a lit voxel goes to white

# --- waterfall flow (FALL faces): lighter streaks run down the sheet, each column at its own speed ---
const FALL_SPEED := 9.0               # voxels per second
const FALL_PERIOD := 5.0              # voxels between two streaks
const FALL_DUTY := 0.38               # share of the period that is lit
const FALL_AMP := 0.22                # how far a lit voxel goes to white

# --- foam (FOAM faces): voxels flicker between the two tones ---
const FOAM_RATE := 4.0
const FOAM_DIP := 0.10                # darker by this much on a dim tick

# --- smoke: one MultiMeshInstance3D of voxel-sized cubes, moved and faded in the vertex shader (1 draw call) ---
const SMOKE_SALT := 0x53304B45
const SMOKE_LIFE := 3.4               # seconds from emitter to gone
const SMOKE_RISE := 1.5               # units the puff climbs in its life
const SMOKE_WIND := Vector2(0.8, 0.6) # same direction as the mist (map_furniture.gd MIST_WIND)
const SMOKE_DRIFT := 0.8              # units the puff leans along the wind in its life
const SMOKE_WOBBLE := 0.10
const SMOKE_SIZE_FROM := 0.7          # cube scale at birth / at death (1 = one voxel)
const SMOKE_SIZE_TO := 1.9
const SMOKE_ALPHA := 0.6
const PUFFS_CHIMNEY := 4
const PUFFS_FIRE := 5
const SMOKE_PER_ENTRY_MAX := 4        # emitters kept per site (a village with more chimneys keeps the first ones in column order)
const SMOKE_CHIMNEY_FROM := Color("f4f1ec")
const SMOKE_CHIMNEY_TO := Color("c9c9d0")
const SMOKE_FIRE_EMBER := Color("ffa040")
const SMOKE_FIRE_FROM := Color("8c8782")
const SMOKE_FIRE_TO := Color("c4c2c0")

## Prefab name -> how its smoke sources are found in the stamped voxels (scripts/world/overworld_anim.gd find_emitters):
##   chimney      a STONE column top that stands higher than a ROOF voxel next to it
##   fire         every ROOF voxel on top of a WOOD / STONE voxel with air on its four sides (campfire flame, brazier flame)
##   fire_centre  the same, but only the flame nearest the middle of the footprint (the shrine's sacred flame, not its lanterns)
## Prefabs not listed here never smoke.
const SMOKE_RULES := {
	"village_a": "chimney", "village_b": "chimney", "village_c": "chimney",
	"battle_campfire": "fire", "start_camp_a": "fire", "elite_braziers": "fire", "elite_tower": "fire",
	"shrine_a": "fire_centre", "shrine_b": "fire_centre", "shrine_c": "fire_centre",
}

# --- mist (map_furniture.gd) adapted to the voxel island ---
## A mist track is dropped where the ground under its disc varies by more than this (a flat sprite over a cliff floats far above the foot).
const MIST_MAX_RELIEF := 2.0
## A cloud floats this far above the top of any prefab (house, tower, wall) its disc overlaps, so it never cuts through one.
const MIST_OBSTACLE_CLEAR := 0.3
## Land bounds are used as given, but a cloud's track keeps at most this share of the land width / depth as inset on each side.
const MIST_MAX_INSET_SHARE := 0.4
