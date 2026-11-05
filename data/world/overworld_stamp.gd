extends RefCounted
## Step 6c2 tunables: prefab stamping (scripts/world/overworld_stamp.gd, applied in overworld_voxel_terrain.gd, markers in run_map_view.gd).
const Voxel = preload("res://data/world/overworld_voxel.gd")

## false = no prefab is stamped, the old room slabs stay.
const ENABLED := true
const SALT := 0x53544D50
## Site type key (OverworldSites TYPE_KEYS + START) -> prefab kind (data/world/overworld_prefab.gd KINDS).
const KIND_OF_TYPE := {
	"START": "start", "BATTLE": "battle", "ELITE": "elite", "ELITE_PASS": "elite_pass", "ELITE_CAVE": "elite_cave", "ELITE_FORT": "elite_fort", "BATTLE_ROTUNDA": "battle_rotunda", "BATTLE_STAIRS": "battle_stairs", "BATTLE_TEMPLE": "battle_temple", "BATTLE_TRUNK": "battle_trunk", "BATTLE_CLIFF": "battle_cliff", "BATTLE_ARCH": "battle_arch", "BATTLE_GATE": "battle_gate", "BATTLE_SCAFFOLD": "battle_scaffold", "BATTLE_TERRACE": "battle_terrace", "BATTLE_FLOOD": "battle_flood", "BATTLE_CHAPEL": "battle_chapel", "BATTLE_CRAG": "battle_crag", "BATTLE_HILL": "battle_hill", "BATTLE_GATEHOUSE": "battle_gatehouse", "BATTLE_HALL": "battle_hall", "CAMPFIRE": "shrine", "SHOP": "village", "BOSS": "fortress", "RIVAL_CAMP": "start", "CASTLE_GATE": "battle_gatehouse",
}

## --- Entrance connector (painted ROAD / TRAIL from the prefab door to the path) ---------------------------------------------
## Width in voxels of the painted band: ROAD for a story road at that door, TRAIL otherwise. Painted only on dry land columns as high as the
## platform that no path, prefab voxel or other footprint already holds; never raised or lowered.
const CONNECT_WIDTH_ROAD := 4
const CONNECT_WIDTH_TRAIL := 2
## A door on another side than the entrance gets a stub this deep (voxels) inward from the footprint edge (prefab voxels keep their columns).
const STUB_DEPTH := 4
## The token stands this many voxels outside the entrance.
const STAND_OUT := 3

## --- Stone skirt ---------------------------------------------------------------------------------------------------------------
## Edge columns of the footprint whose outside neighbour is at least SKIRT_MIN_DROP voxels lower (a filled side) get STONE voxels over
## the face, at most SKIRT_DEPTH deep from the platform top. Columns beside a path column and voxels a prefab already holds are kept.
const SKIRT_ENABLED := true
const SKIRT_MIN_DROP := 2
const SKIRT_DEPTH := 8

## --- Colours of stamped voxels (face_color of OverworldVoxelTerrain) -------------------------------------------------------------
## Material id -> tones. Top faces use tone 1 for ALT_PCT of the columns, side faces alternate tone by COURSE_VOX rows of height.
## ROAD / TRAIL use the path colours, WATER the river colours.
const ALT_PCT := 18
const COURSE_VOX := 2
const TONES := {
	Voxel.GRASS: [Color("8fcf8a"), Color("82c07d")],
	Voxel.CLAY: [Color("e8b08c"), Color("dca27e")],
	Voxel.STONE: [Color("9a9a9f"), Color("8a8a91")],
	Voxel.WOOD: [Color("a9774d"), Color("96683f")],
	Voxel.ROOF: [Color("d9825f"), Color("c6704f")],
	Voxel.ROCK: [Color("7a5a45"), Color("6b4e3b")],
	Voxel.ROOT: [Color("4a3a30"), Color("3d2f26")],
	Voxel.BUSH: [Color("3f8f58"), Color("357f4c")],
	Voxel.PLANK: [Color("b0804c"), Color("a1733f")],
	Voxel.FORD: [Color("a4a6b0"), Color("969aa4")],
}

## --- Markers (run_map_view.gd) ------------------------------------------------------------------------------------------------
## A stamped room has no slab (it would cover the prefab): a thin frame along the footprint edge takes its place and blinks like the slab did.
const FRAME_WIDTH := 0.2
const FRAME_HEIGHT := 0.12

## --- Step 6c3: ruin scatter (scripts/world/overworld_scatter.gd, applied by OverworldStamp after the story prefabs) -----------------
## Scenery prefabs (data/world/overworld_prefab.gd KINDS["scenery"]) stand on mesa tops and RUINED_HILL ground. All numbers are cells unless noted.
## false = no scenery ruins.
const SCATTER_ENABLED := true
const SCATTER_SALT := 0x52554E53
## Ruins placed per island: a seeded count in SCATTER_MIN .. SCATTER_MAX (fewer only when the ground runs out, the test then fails).
const SCATTER_MIN := 6
const SCATTER_MAX := 12
## Cells kept free around every site footprint, path column and stamped column (connector, skirt).
const SCATTER_CLEAR := 1
## Cells kept free between two ruins. Relaxed by one cell when fewer than SCATTER_MIN fit.
const SCATTER_SPACING := 2
## Seeded offset of the ruin inside its start cell, +- this many voxels.
const SCATTER_JITTER := 1

## --- Special elites (KIND_OF_TYPE "ELITE_PASS", "ELITE_CAVE", "ELITE_FORT", "BATTLE_ROTUNDA", "BATTLE_STAIRS", "BATTLE_TEMPLE", "BATTLE_TRUNK", "BATTLE_CLIFF", "BATTLE_ARCH", "BATTLE_GATE", "BATTLE_SCAFFOLD", "BATTLE_TERRACE", "BATTLE_FLOOD", "BATTLE_CHAPEL", "BATTLE_CRAG", "BATTLE_HILL", "BATTLE_GATEHOUSE", "BATTLE_HALL"): own colours, so it reads as the island's cliffs and a dark cave -------------
## Columns of that prefab take these tones instead of TONES (OverworldVoxelTerrain._stamp_color). ROCK sides take the island cliff strata
## (data/world/overworld_strata.gd TONES, same bands), ROCK tops PASS_ROCK_TOP (meadow grass like the mesa tops). CLAY = the cave lining.
const PASS_TONES := {
	Voxel.STONE: [Color("b4b4b9"), Color("a2a2a8")],   # the castle's grey masonry
	Voxel.CLAY: [Color("a88a80"), Color("987a72")],    # cave walls, floor and ceiling (owner: lighter, was 4a3b3c / 3c3032)
	# Greens and trunks = the map's trees (data/world/overworld_props.gd LEAF_RAMP / TRUNK_TONES, the castle's BUSH / WOOD) (owner).
	Voxel.ROOT: [Color("6fa06a"), Color("5c8d58")],    # ivy (was 54a874 / 3a8460)
	Voxel.BUSH: [Color("6fa06a"), Color("5c8d58")],
	Voxel.WOOD: [Color("9c7a5c"), Color("8a6b50")],    # tree trunks, posts
	Voxel.PLANK: [Color("b0804c"), Color("a1733f")],
}
const PASS_ROCK_TOP: Array[Color] = [Color("a8dcb0"), Color("7cc494")]

## --- Step 6c3: decor (scripts/world/overworld_decor.gd) ---------------------------------------------------------------------------
## false = the old landmark models (stones, arch, tower, skull) are not picked while the terrain carries a stamp plan.
const DECOR_OLD_LANDMARKS := false
## true = pines, trees, spires and micro props keep one cell away from every stamped column (prefabs, skirts, connectors, ruins).
const DECOR_KEEP_OFF_STAMPS := true
