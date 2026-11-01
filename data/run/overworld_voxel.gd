class_name OverworldVoxel
extends RefCounted
## Tunables for VoxelWorld (step 1a). Phase 0 budget may change VOXEL_SIZE / MAX_HEIGHT.

const VOXEL_SIZE := 0.25
## Step 3b: the underside hangs up to ~110 voxels below the plane, the tallest mesa adds ~50: column budget.
const MAX_HEIGHT := 224
const STAGE_SALT := 0x564F5845
const DEBUG_HASH := true
## Step 1c debug toggle: true = overworld terrain is drawn from VoxelWorld + mesher, false = the old Slab mesh.
const PARITY_VOXEL_TERRAIN := true

const AIR := 0
const GRASS := 1
const CLAY := 2
const STONE := 3
const ROAD := 4
const TRAIL := 5
const WATER := 6
const WOOD := 7
const ROOF := 8
const ROCK := 9
const ROOT := 10
const BUSH := 11
const FALL := 12   # step 3c: waterfall sheet (sea columns beside the rim)
const FOAM := 13   # step 3c: foam pile and spray at the end of a waterfall
const PLANK := 14  # step 5c-1: bridge deck (WOOD = rails and posts)
const FORD := 15   # step 5c-1: ford stepping stone over the water

## id -> palette key. Index = id. Palette colours arrive in 8a.
const MATERIAL_KEYS: Array[String] = [
	"air", "grass", "clay", "stone", "road", "trail",
	"water", "wood", "roof", "rock", "root", "bush",
	"fall", "foam", "plank", "ford",
]

## Placeholder colours, index = material id. Replaced by overworld_palette.gd in 8a.
const COLORS: Array[Color] = [
	Color(0, 0, 0, 0),
	Color("8fcf8a"), Color("e8b08c"), Color("9a9a9f"), Color("e6d5a8"), Color("b8a070"),
	Color("8ec9ea"), Color("a9774d"), Color("d9825f"), Color("7a5a45"), Color("4a3a30"), Color("3f8f58"),
	Color("a6dcf3"), Color("f6fcff"), Color("b0804c"), Color("a4a6b0"),
]

## Per-face shade, order = VoxelChunkMesher face order: +Y, -Y, +X, -X, +Z, -Z.
const FACE_SHADE: Array[float] = [1.0, 0.5, 0.8, 0.65, 0.72, 0.58]

const CHUNK_SIZE := 16
## Greedy meshing: the chunk mesher merges neighbouring coplanar faces of one colour into one quad (animated water / fall / foam faces and
## meshers with a per-corner vertex_color_hook stay one quad per voxel face). false = one quad per visible voxel face, as before.
const GREEDY_MESH := true
