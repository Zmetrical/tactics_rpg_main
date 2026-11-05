extends RefCounted
## Step 7b tunables: region placement + noise clumping of trees and props (scripts/world/overworld_dressing.gd, applied by overworld_decor.gd).
## All distances are cells unless noted. Heights are voxels (OverworldVoxel.VOXEL_SIZE world units each).
const Style = preload("res://data/world/overworld_style.gd")

## false = the old biome based pines / trees / spires / micro props are used instead.
const ENABLED := true
const SALT := 0x44525353
## Debug key (read by scripts/world/debug/overworld_dressing_debug.gd): cycles dressing on / dressing hidden / exclusion map.
const DEBUG_KEY := KEY_F2

## One MultiMeshInstance3D per species and chunk of CHUNK_CELLS x CHUNK_CELLS cells.
const CHUNK_CELLS := 16
## Offset of a prop inside its cell, +- this many cells (props never leave their cell).
const JITTER := 0.15

## Species -> MapModels kind (data/world/map_models.gd). A tree takes one of the SCALE_TIERS (height / width factor) by a seeded roll and never
## gets the same species AND tier as its west or north neighbour.
const SPECIES: Array[String] = ["round", "pine", "blossom", "bush", "flowers", "boulder", "fence", "lantern", "mushroom", "stones"]
const MODEL_OF := {
	"round": "tree", "pine": "pine", "blossom": "blossom", "bush": "bush", "flowers": "flowers", "boulder": "boulder",
	"fence": "fence", "lantern": "lantern", "mushroom": "mushroom", "stones": "stones",
}
const TREE_SPECIES: Array[String] = ["pine", "round", "blossom"]
const SCALE_TIERS: Array[float] = [0.85, 1.0, 1.2]

## Exclusions: a prop never stands on water, never on a cell closer than these many cells to:
const PATH_RING := 1       # path columns of the voxel path plan (roads, trails, stairs, tunnel mouths)
const BRIDGE_RING := 1     # bridge / ford cells
const FOOT_RING := 2       # site footprints (layout rooms and stamp plan footprints)
const STAMP_RING := 1      # every other stamped column (prefab voxels, skirts, connector paint, ruins)
## Steep faces: a cell with a land neighbour (4-way) at least STEEP_VOX voxels HIGHER is the foot of a cliff and stays empty; so does a cell
## flagged flat_wall (retaining wall). A cell with a neighbour at least STEEP_VOX voxels LOWER (or the sea) is a lip: only LIP_SPECIES stand there.
const STEEP_VOX := 3
const LIP_SPECIES: Array[String] = ["bush", "flowers", "pine", "round"]

## Noise
const CLUMP_FREQ := 0.16       # tree clump noise, about 5-6 cell clumps
const CLUMP_OCTAVES := 2
const CLEAR_FREQ := 0.055      # clearing noise, big soft patches
const SPECIES_FREQ := 0.11     # species mix noise (smooth: neighbours tend to share a species, a seeded roll mixes them)
const SPECIES_ROLL_W := 0.3    # share of the species pick that comes from the per-cell roll
const FIELD_FREQ := 0.09
const BANK_REACH := 3          # cells from water that count as a bank
const SCORE_JITTER := 0.12     # per-cell roll added to the clump score

## Camps (DEEP_FOREST): round clearings with a ring of boulders.
const CAMP_PER_CELLS := 450    # one camp per this many cells of a forest group (at least one when the group has CAMP_MIN_CELLS)
const CAMP_MIN_CELLS := 120
const CAMP_RADIUS := 3
const CAMP_SPACING := 12
const CAMP_TRIES := 40

## Standing stones (LAVENDER_GROVE): cells between two stone groups.
const STONES_SPACING := 7

## Village basin fields: rows of flowers.
const FIELD_SHARE := 0.30      # share of the group's cells that become field (tree cells and exclusions drop out)
const FIELD_MIN_NEIGHBOURS := 1   # a field cell with fewer field neighbours (4-way) is dropped

## Lanterns: just outside the footprint ring, in VILLAGE_BASIN and LAVENDER_GROVE.
const LANTERN_CHANCE := 0.10
const LANTERN_SPACING := 4

## Group = region kind (Style.REGION_*), GROUP_MESA = any cell with a mesa id (mesa tops and rims, whatever the region says).
const GROUP_MESA := 6
const GROUP_NAMES: Array[String] = ["DEEP_FOREST", "CLIFF_TERRACES", "RIVER_VALLEY", "LAVENDER_GROVE", "VILLAGE_BASIN", "RUINED_HILL", "MESA_TOP"]
## Groups the test reads as "lowland" (tree cover LOWLAND_MIN .. LOWLAND_MAX) and the mesa tops (at most MESA_MAX).
const LOWLAND_GROUPS: Array[int] = [Style.REGION_DEEP_FOREST, Style.REGION_RIVER_VALLEY]
const LOWLAND_MIN := 0.45
const LOWLAND_MAX := 0.60
const MESA_MAX := 0.08
## Groups smaller than this many dry cells are not asserted on by the test.
const TEST_MIN_CELLS := 60

## Per group profile.
##  cover        target share of the group's dry land cells that hold a tree (best clump score first, so exact up to what is free)
##  clear        share of the group's cells that become clearings (lowest clearing noise), no tree there
##  mix          tree species weights (normalised)
##  bank / lip   score bonus for bank cells / lip cells (0 = none); lip_trees: trees may stand on lips
##  bush, boulder, mushroom, flowers   chance per free cell (one prop per cell, in that order); flowers follow the clump noise
##  lip_flowers  chance of a flower on a lip cell (flower strips)
##  stones       standing stones per 100 cells of the group
##  fields       flower fields
const PROFILES := {
	Style.REGION_DEEP_FOREST: {
		"cover": 0.56, "clear": 0.14, "mix": {"pine": 0.45, "round": 0.40, "blossom": 0.15},
		"bank": 0.0, "lip": 0.0, "lip_trees": false,
		"bush": 0.10, "boulder": 0.015, "mushroom": 0.05, "flowers": 0.0, "lip_flowers": 0.0, "stones": 0.0, "fields": false,
	},
	Style.REGION_LAVENDER_GROVE: {
		"cover": 0.30, "clear": 0.0, "mix": {"pine": 0.10, "round": 0.20, "blossom": 0.70},
		"bank": 0.0, "lip": 0.0, "lip_trees": false,
		"bush": 0.03, "boulder": 0.0, "mushroom": 0.0, "flowers": 0.22, "lip_flowers": 0.0, "stones": 0.9, "fields": false,
	},
	Style.REGION_RIVER_VALLEY: {
		"cover": 0.52, "clear": 0.10, "mix": {"pine": 0.25, "round": 0.35, "blossom": 0.40},
		"bank": 0.5, "lip": 0.0, "lip_trees": false,
		"bush": 0.08, "boulder": 0.02, "mushroom": 0.0, "flowers": 0.03, "lip_flowers": 0.0, "stones": 0.0, "fields": false,
	},
	Style.REGION_CLIFF_TERRACES: {
		"cover": 0.10, "clear": 0.0, "mix": {"pine": 0.50, "round": 0.40, "blossom": 0.10},
		"bank": 0.0, "lip": 1.0, "lip_trees": true,
		"bush": 0.06, "boulder": 0.02, "mushroom": 0.0, "flowers": 0.02, "lip_flowers": 0.5, "stones": 0.0, "fields": false,
	},
	Style.REGION_VILLAGE_BASIN: {
		"cover": 0.06, "clear": 0.0, "mix": {"pine": 0.10, "round": 0.60, "blossom": 0.30},
		"bank": 0.0, "lip": 0.0, "lip_trees": false,
		"bush": 0.02, "boulder": 0.0, "mushroom": 0.0, "flowers": 0.0, "lip_flowers": 0.0, "stones": 0.0, "fields": true,
	},
	Style.REGION_RUINED_HILL: {
		"cover": 0.05, "clear": 0.0, "mix": {"pine": 0.30, "round": 0.40, "blossom": 0.30},
		"bank": 0.0, "lip": 0.0, "lip_trees": false,
		"bush": 0.07, "boulder": 0.08, "mushroom": 0.0, "flowers": 0.01, "lip_flowers": 0.0, "stones": 0.0, "fields": false,
	},
	GROUP_MESA: {
		"cover": 0.05, "clear": 0.0, "mix": {"pine": 0.30, "round": 0.40, "blossom": 0.30},
		"bank": 0.0, "lip": 0.0, "lip_trees": false,
		"bush": 0.06, "boulder": 0.05, "mushroom": 0.0, "flowers": 0.02, "lip_flowers": 0.0, "stones": 0.0, "fields": false,
	},
}

## Debug overlay colours of the exclusion map, by reason (REASON_* of scripts/world/overworld_dressing.gd).
const REASON_COLORS := {
	1: Color(0.25, 0.55, 1.0, 0.55),    # WATER
	2: Color(1.0, 0.55, 0.1, 0.55),     # PATH
	3: Color(1.0, 1.0, 1.0, 0.55),      # BRIDGE
	4: Color(0.9, 0.2, 0.9, 0.55),      # FOOT
	5: Color(0.95, 0.85, 0.2, 0.55),    # STAMP
	6: Color(0.9, 0.15, 0.15, 0.55),    # STEEP
	7: Color(0.4, 0.4, 0.4, 0.55),      # EDGE
}
const CLEAR_COLOR := Color(0.3, 1.0, 0.5, 0.35)
const LIP_COLOR := Color(0.3, 0.9, 0.9, 0.35)
const DEBUG_LIFT := 0.04
