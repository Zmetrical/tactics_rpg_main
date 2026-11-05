extends RefCounted
## Step 7a tunables: tree / prop variants (scripts/world/overworld_prop_variants.gd) and their preview
## (scenes/run/prop_preview.tscn, scripts/tools/prop_preview.gd).
## A species has VARIANTS[species] voxel models, each made from a seeded rule (trunk height, crown size / shape, colour tier).
## One voxel = OverworldVoxel.VOXEL_SIZE (0.25), so 4 voxels = 1 cell. Model origin = ground centre (x, z centred on voxel 0,0; y = 0 is the ground).
const Pal = preload("res://data/world/overworld_palette.gd")
const Voxel = preload("res://data/world/overworld_voxel.gd")

const SALT := 0x7A9F0E
## Print one line per species (variant count, voxel counts, hash) and the build time.
const DEBUG_HASH := true
const PRINT_TIMING := true

## Species names, in preview row order. 7b picks the species by region.
const SPECIES: Array[String] = [
	"round_tree", "pine", "blossom_tree", "bush", "flower_patch", "boulder_cluster", "fence", "lantern", "mushroom",
]
## Variants per species (5..8).
const VARIANTS := {
	"round_tree": 8, "pine": 8, "blossom_tree": 8, "bush": 6, "flower_patch": 6,
	"boulder_cluster": 6, "fence": 5, "lantern": 5, "mushroom": 6,
}
## A variant equal (same voxels) to an earlier one of its species is re-rolled with a new rng stream, at most this many times.
const REROLL_TRIES := 12

## MultiMeshInstance3D grouping (per species, per variant, per chunk). Chunk = CHUNK_CELLS x CHUNK_CELLS world units (1 cell = 1 unit).
## Bigger = fewer draw calls, coarser culling.
const CHUNK_CELLS := 16

## --- Colours. Ramps are light -> dark; "tier" = ramp index of the body colour, the top voxels of a crown / rock use tier - 1. -------------------
## Tree / bush crowns use the castle's tree greens (data/world/overworld_castle_cfg.gd TONES BUSH 6fa06a / 5c8d58) so every tree on the map
## matches the castle's groves (owner). Was Pal.GRASS_MINT (mint .. deep pine).
const LEAF_RAMP: Array = [Color("6fa06a"), Color("6fa06a"), Color("5c8d58"), Color("5c8d58"), Color("5c8d58")]
const LAVENDER_RAMP: Array = Pal.LAVENDER
const PINK_RAMP: Array = [Color("fbdce8"), Color("f2b0cc"), Color("de88ae")]
## Blossom crowns lavender / pink (owner reference image); [LEAF_RAMP] = green like the round tree.
const BLOSSOM_RAMPS: Array = [LEAF_RAMP]   # owner: no pink trees, blossom trees green like the others (was [LAVENDER_RAMP, PINK_RAMP])
const TRUNK_TONES: Array[Color] = [Color("9c7a5c"), Color("8a6b50")]   # the castle's WOOD tones (was 7c5c3c / 684c30)
const STONE_RAMP: Array = Pal.STONE
const WOOD_TONES: Array[Color] = [Color("b0804c"), Color("a9774d")]
const WOOD_DARK := Color("684c30")
const FLOWER_COLORS: Array[Color] = [Color("f8e070"), Color("fff4f0"), Color("f088b0"), Color("c8aee8"), Color("f8b890")]
const BERRY_COLORS: Array[Color] = [Color("f088b0"), Color("f8e070")]
const LANTERN_GLOW: Array[Color] = [Color("ffe9a0"), Color("ffd080"), Color("fff4c8")]
const MUSHROOM_CAPS: Array[Color] = [Color("e8788c"), Color("f0a090"), Color("c8aee8")]
const MUSHROOM_STEM := Color("fff0dc")
const MUSHROOM_SPOT := Color("fff8f0")

## --- Preview ----------------------------------------------------------------------------------------------------------------------
const PREVIEW_PREV_KEY := KEY_LEFT      # species (field view)
const PREVIEW_NEXT_KEY := KEY_RIGHT
const PREVIEW_MODE_KEY := KEY_SPACE     # variant grid <-> neighbour field
const PREVIEW_YAW_LEFT_KEY := KEY_Q
const PREVIEW_YAW_RIGHT_KEY := KEY_E
const PREVIEW_RESEED_KEY := KEY_R       # next seed
const PREVIEW_GAP := 1.75               # world units between two variants (grid view), centre to centre
const PREVIEW_FIELD := Vector2i(16, 10) # cells (field view): one prop per cell, picked with the no-identical-neighbour rule
const PREVIEW_BG := Color("e8dcc4")
const PREVIEW_GROUND := Color("a8dcb0")
const PREVIEW_SEED := 12345
const PREVIEW_YAW_START := 35.0
const PREVIEW_PITCH := 35.0
const PREVIEW_ZOOM_STEP := 1.1
