extends RefCounted
## Step 6a tunables: prefab files (scripts/world/overworld_prefab.gd) and their preview (scenes/run/prefab_preview.tscn, scripts/tools/prefab_preview.gd).
## A prefab is one text file in DIR, see the header of scripts/world/overworld_prefab.gd for the format.

## Folder scanned by OverworldPrefab.load_dir(). Only files with extension EXT are read, sorted by file name.
## An exported build must include these files (Export > Resources > filters: data/world/prefabs/*).
const DIR := "res://data/world/prefabs"
const EXT := "txt"
## Print one line per loaded prefab (size, voxel count, hash) and the load time.
const DEBUG_HASH := true
const PRINT_TIMING := true

## --- Step 6b: prefab names by kind (file names without extension; files made by tools/make_prefabs.py) ----------------------------
## Story kinds sit on node footprints (6c picks a variant by seed), scenery is scattered by terrain. All story prefabs face S and have a door.
const KINDS := {
	"village": ["village_a", "village_b", "village_c"],
	"shrine": ["shrine_a", "shrine_b", "shrine_c"],
	"fortress": ["fortress_a", "fortress_b", "fortress_c"],
	"start": ["start_camp_a", "start_camp_b"],
	"battle": ["battle_banner", "battle_campfire", "battle_circle", "battle_signpost"],
	"elite": ["elite_tower", "elite_braziers"],
	"scenery": ["ruin_arch", "ruin_wall", "ruin_tower", "ruin_circle", "ruin_terraces"],
	## The one ELITE_PASS node per island (data/world/overworld_sites.gd): mountain pass set piece made by tools/make_landmarks.py.
	"elite_pass": ["ruin_mountain_pass"],
	"elite_cave": ["scenery_cave_gate"],   # the ELITE_CAVE node, same tool
	"elite_fort": ["ruin_arena_fortress"],   # the ELITE_FORT node, same tool
	"battle_rotunda": ["ruin_gothic_rotunda"],   # the BATTLE_ROTUNDA node (one overworld battle per island), same tool
	"battle_stairs": ["ruin_courtyard_stairway"],   # the BATTLE_STAIRS node, same tool
	"battle_temple": ["ruin_overgrown_temple"],   # the BATTLE_TEMPLE node, same tool
	"battle_trunk": ["scenery_hollow_trunk"],   # the BATTLE_TRUNK node, same tool
	"battle_cliff": ["scenery_cliff_cave"],   # the BATTLE_CLIFF node, same tool
	"battle_arch": ["ruin_overhang_arch"],   # the BATTLE_ARCH node, same tool
	"battle_gate": ["castle_water_gate"],   # the BATTLE_GATE node, same tool
	"battle_scaffold": ["ruin_scaffold_tower"],   # the BATTLE_SCAFFOLD node, same tool
	"battle_terrace": ["ruin_arched_terrace"],   # the BATTLE_TERRACE node, same tool
	"battle_flood": ["ruin_flooded_gate"],   # the BATTLE_FLOOD node, same tool
	"battle_chapel": ["ruin_chapel_shrine"],   # the BATTLE_CHAPEL node, same tool
	"battle_crag": ["ruin_crag_castle"],   # the BATTLE_CRAG node, same tool
	"battle_hill": ["ruin_hilltop_rotunda"],   # the BATTLE_HILL node, same tool
	"battle_gatehouse": ["castle_heavy_gatehouse"],   # the BATTLE_GATEHOUSE node, same tool
	"battle_hall": ["ruin_elevated_hall"],   # the BATTLE_HALL node, same tool
}

## --- Preview ---------------------------------------------------------------------------------------------------------------
## Left / right = previous / next prefab, Q / E = turn the view 90 degrees, P = show / hide footprint, pivot and entrance markers,
## mouse wheel = zoom. All 8 variants (4 rotations x mirror) are laid out in a grid: top row unmirrored, bottom row mirrored.
const PREVIEW_PREV_KEY := KEY_LEFT
const PREVIEW_NEXT_KEY := KEY_RIGHT
const PREVIEW_YAW_LEFT_KEY := KEY_Q
const PREVIEW_YAW_RIGHT_KEY := KEY_E
const PREVIEW_MARKERS_KEY := KEY_P
const PREVIEW_MARKERS_START_ON := true
const PREVIEW_COLUMNS := 4
const PREVIEW_GAP_VOX := 4            # empty voxels between two variants
const PREVIEW_BG := Color("e8dcc4")
const PREVIEW_YAW_START := 45.0       # degrees
const PREVIEW_PITCH := 35.0           # degrees looking down
const PREVIEW_ZOOM_STEP := 1.1
const PLATE_COLOR := Color(1.0, 1.0, 1.0, 0.35)
const PIVOT_COLOR := Color("d03030")
const ENTRANCE_COLOR := Color("30b050")
