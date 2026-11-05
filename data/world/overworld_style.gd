extends RefCounted
## Look of one overworld biome: terrain numbers. overworld_terrain.gd reads a style dictionary, so a new
## biome is another const with the same keys. Distances are overworld units (1 unit = 1 block).
## Colours are not stored here: they come from gbc_palette.gd (or shades of it) through the static
## functions below.
const Palette = preload("res://ui/theme/gbc_palette.gd")
## Same blue as a fight's reachable tiles (battle_view.gd HL_REACH). A copy: naming the battle view here stopped headless tests that extend
## a test from loading, because the battle view names the RunState autoload.
const REACH_TINT := Color(0.2, 0.5, 1.0, 0.35)
const TerrainTiles = preload("res://scripts/battle/terrain_tiles.gd")
const Pal = preload("res://data/world/overworld_palette.gd")   # step 8a: world colours (grass, forest, rock, soil, water, bank) read it; the battle palette is untouched
## Noise seed = run seed ^ this. Never the layer index.
const NOISE_SALT := 0xC0FFEE
## Baked slab light, from the top-left of the screen: share of the colour kept by top faces and by wall /
## step faces that face the left or the right of the screen. Seen from the map's first camera yaw, which is
## Stage3D.CAM_START_YAW + this offset (the same -90 as RunMapView.START_YAW_OFFSET).
const LIGHT_TOP := 1.0
const LIGHT_LEFT := 0.85
const LIGHT_RIGHT := 0.70
const VIEW_YAW_OFFSET := -90.0
## Biome ids, as returned by the terrain's biome_at(cell).
const MEADOW := 0
const FOREST := 1
const ROCK := 2
const BIOME_NAMES: Array[String] = ["meadow", "forest", "rock"]
## Stored in the terrain's per-cell biome array for cells outside the land mask (no block there). Not a biome:
## it has no entry in BIOME_NAMES, and terrain.biome_at(cell) returns "" for such cells.
const NONE := 3
## Land mask (overworld_terrain.gd, step 19). A cell is land when its distance d to the nearest room footprint or
## corridor cell is below COAST_R0 + n * COAST_A, n = 2-octave noise (seed ^ NOISE_SALT) in -1..1. Cells nearer than
## COAST_FORCE_D are always land, which keeps every room / corridor cell at least COAST_MIN_CLEAR cells from the coast
## (d is a chamfer distance, up to ~8% above the true distance: 3.6 / 1.0824 = 3.3 >= 3).
const COAST_R0 := 8.0
const COAST_A := 5.0
const COAST_NOISE_FREQ := 0.07
const COAST_OCTAVES := 2
const COAST_NOISE_OFFSET := 3000.0   # noise sample offset, so the coast does not follow the hill noise
const COAST_MIN_CLEAR := 3.0
const COAST_FORCE_D := 3.6
## Extra radius towards the boss (east) end of the layout, ramped in from the layout's centre. 0 = off (the brief's
## numbers as given). Raise it if the main range has too little land east of the boss room to rise.
const COAST_EAST_BONUS := 0.0
## Spire props (overworld_decor.gd): only on rock at or above this level (massif summits and upper slopes), in clumps.
const SPIRE_MIN_LEVEL := 4
const SPIRE_DENSITY := 0.3       # chance per qualifying cell at the centre of a clump
const SPIRE_CLUMP_FREQ := 0.22   # clump noise: roughly 4-5 cell clumps
const SPIRE_CLUMP_FROM := 0.50   # clump noise (0..1) where the density starts / is full
const SPIRE_CLUMP_TO := 0.70
const SPIRE_LONE_RADIUS := 3     # a spire with no other spire within this many cells (8-way, out to this radius) is dropped
const GRASSLAND := {
	# --- heightmap (sampled once per 1x1 block, then quantized to Stage3D.STEP levels) ---
	"vertex_step": 1.0,         # one sample per block; keep at 1.0
	"margin": 12.0,             # terrain extends this far past layout.bounds
	"level_max": 3,             # blocks are 0..3 levels high, like the battle's H0..H3
	"hill_amp": 1.5,            # = level_max * STEP, so the hills use every level
	"hill_freq": 0.07,
	"hill_octaves": 2,
	"hill_floor": 0.30,         # noise (0..1) below this is flat meadow, above it hills rise to hill_peak
	"hill_peak": 0.85,
	# Hills grow with smoothstep(0, mask_radius, distance - flat radius). Cells whose centre lies within
	# the flat radius are level 0 (a cell centre is at most 0.71 from a road point, road_flat is 1.1).
	"mask_radius": 3.0,
	"road_flat": 1.1,
	"node_flat": 2.0,
	# --- diorama slab (overworld_terrain.gd): a block of land with a natural silhouette (land mask, COAST_* above) ---
	# The grid the mask lives on is layout.bounds grown by max(slab_margin, COAST_R0 + COAST_A + COAST_EAST_BONUS + 2); slab_margin and
	# slab_extra_east now only define the "old rectangle" the build log compares the land cell count with.
	"slab_margin": 9.0,         # slab = layout.bounds grown by this; keep >= decor_margin + tree_radius so nothing hangs off the edge
	"slab_level": 1,            # flat height level of every cell (top at level * Stage3D.STEP); heights never depend on colour
	"slab_depth": 3.0,          # side wall height below the level-0 plane (y = 0)
	"slab_lip": 0.3,            # grass lip: the top band of the side wall; soil below it
	# --- rolling height (levels 1..roll_level_max, from noise; hill_freq / hill_octaves set the noise) ---
	"roll_level_max": 2,
	"roll_from": 0.40,          # noise (0..1) below this stays level 1; above roll_to it reaches roll_level_max (before rounding)
	"roll_to": 0.60,
	"flat_blend": 4.0,          # cells over which height blends to level 1 around every room / corridor cell (smoothstep)
	# --- biomes (overworld_terrain.gd). Levels below are absolute (meadow rolls 1..roll_level_max) ---
	"meadow_share_min": 0.62,   # meadow is a random share in this range of all land cells; forests fill what the massifs leave
	"meadow_share_max": 0.68,
	# --- massifs (overworld_terrain.gd): rock masses that rise from a wide base ---
	"slab_extra_east": 7.0,     # extra slab margin on the boss (east) side, so the main range can be 8-12 cells deep clear of the boss room
	"massif_clear": 4.0,        # no massif cell within this distance of a room or corridor cell (= flat_blend: the blend zone stays free)
	"massif_depth_min": 8,      # main range: a band along the boss edge of the slab, this many cells deep (random in range)
	"massif_depth_max": 12,
	"massif_taper": 6.0,        # the main range's two ends taper over this many cells along the edge
	"massif_small_min": 2,      # smaller massifs elsewhere on the slab
	"massif_small_max": 3,
	"massif_small_r_min": 7.5,  # their base radius, in cells (before the outline noise)
	"massif_small_r_max": 10.0,
	"massif_len_min": 0.75,     # the main range keeps at least this share of the edge length when fitting the rock share
	"massif_small_scale_min": 0.8,   # smallest size factor the small massifs shrink to (below it they would not reach the summit levels)
	"massif_foot_level": 2,     # height at the outer ring of every massif
	"massif_peak_min": 5,       # summit height varies between these (ridged noise)
	"massif_peak_max": 6,
	"massif_step_min": 1.5,     # cells inward per level; the slope is fitted to each massif's depth inside this range
	"massif_step_max": 2.0,
	"massif_freq": 0.09,        # ridged noise (seed ^ NOISE_SALT) for outline and summit
	"massif_octaves": 3,
	"massif_edge_amp": 3.5,     # outline wobble, cells
	"massif_level_noise": 0.8,  # summit wobble, +- levels
	"massif_min_cells": 24,     # a rock patch smaller than this (cut off by the blend zone) is dropped
	"rock_share_min": 0.13,     # share of all cells that is rock; the brief asks 12-18%, this leaves room for the notches below
	"rock_share_max": 0.17,
	"border_max_run": 8,        # no biome border runs straight for more than this many cells
	"forest_count_min": 3,
	"forest_count_max": 5,
	"forest_min_cells": 40,
	"forest_clear": 2.0,        # forest cells are at least this far from a room or corridor cell (never within 1 cell)
	"forest_edge_noise": 3.0,   # raggedness of the region edge, in cells
	"forest_noise_freq": 0.15,
	# --- road tiles and decoration (overworld_decor.gd) ---
	"road_lift": 0.01,          # road tiles sit this far above the block tops (battle HIGHLIGHT_LIFT)
	"decor_margin": 8.0,        # scatter area = layout.bounds grown by this
	"max_slope": 0.7,           # no trees/rocks where the ground is steeper (rise over run)
	"tree_count": 380,          # targets; fewer are placed when the grass runs out
	"tree_radius": 0.65,        # spacing: two things never overlap (radius sum)
	"tree_h_min": 0.2,          # only on grass: ground height between these
	"tree_h_max": 2.0,
	"tree_road_clear": 1.5,
	"tree_node_clear": 3.0,
	"tree_noise_freq": 0.09,    # density noise: clumps and forests
	"tree_dens_from": 0.50,     # noise (0..1) where density starts / is full
	"tree_dens_to": 0.72,
	"tree_base_density": 0.04,  # chance floor outside the clumps (lone trees)
	"tree_scale_min": 0.8,      # scatter still draws these (keeps the rng stream), sprites ignore them
	"tree_scale_max": 1.35,
	"rock_count": 60,
	"rock_radius": 0.8,
	"rock_h_min": 0.2,
	"rock_h_max": 2.4,
	"rock_road_clear": 1.5,
	"rock_node_clear": 3.0,
	"rock_noise_freq": 0.13,
	"rock_dens_from": 0.55,
	"rock_dens_to": 0.80,
	"rock_base_density": 0.03,
	"rock_scale_min": 0.6,
	"rock_scale_max": 1.2,
}
## Slab colours, all shades of gbc_palette colours. Top: meadow green. Lip: the same green, darker (side wall,
## upper band). Soil: the palette's orange pulled dark to a brown (side wall, lower band).
static func grass_top_color() -> Color:
	return Pal.GRASS_MID
static func grass_lip_color() -> Color:
	return Pal.GRASS_DARK
## Grass tops (owner): "checker" = the two grass tiles alternate per cell (the tactics grid look, as before); "patches" = soft uneven
## patches of the two tiles (value noise, GRASS_PATCH_CELLS feature size); "flat" = one grass colour everywhere.
const GRASS_PATTERN := "patches"
const GRASS_PATCH_CELLS := 5.0
const GRASS_PATCH_SALT := 0x6A55
## Which of the two grass tiles world cell (wx, wz) gets (the `alt` of top_color), by GRASS_PATTERN.
static func grass_alt(wx: int, wz: int) -> bool:
	match GRASS_PATTERN:
		"checker":
			return posmod(wx + wz, 2) == 1
		"flat":
			return false
		_:
			var fx := float(wx) / GRASS_PATCH_CELLS
			var fz := float(wz) / GRASS_PATCH_CELLS
			var ix := floori(fx)
			var iz := floori(fz)
			var tx := fx - float(ix)
			var tz := fz - float(iz)
			tx = tx * tx * (3.0 - 2.0 * tx)
			tz = tz * tz * (3.0 - 2.0 * tz)
			var a := lerpf(_lattice(ix, iz), _lattice(ix + 1, iz), tx)
			var b := lerpf(_lattice(ix, iz + 1), _lattice(ix + 1, iz + 1), tx)
			return lerpf(a, b, tz) > 0.5
static func _lattice(x: int, z: int) -> float:
	var h := ((x * 73856093) ^ (z * 19349663) ^ GRASS_PATCH_SALT) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
	h = h ^ (h >> 16)
	return float(h & 0xffff) / 65535.0
## Ground colour of a cell's top. Meadow alternates two grass tiles (alt = grass_alt(), GRASS_PATTERN); forest is a dark
## green; rock is the palette's gray, lighter than its side.
static func top_color(biome: int, alt: bool, level: int = 0) -> Color:
	match biome:
		FOREST:
			return Pal.FOLIAGE_LIGHT
		ROCK:
			# Rock tops drawn as meadow grass: the pale grey tops read as white patches on the massif. rock_top_color() kept, unused.
			return Pal.GRASS_LIGHT if alt else Pal.GRASS_MID
		_:
			return Pal.GRASS_LIGHT if alt else Pal.GRASS_MID
## Rock top: the palette's gray, lighter the higher the cell stands (massif summits read as pale caps).
const ROCK_LIGHTEN := 0.4             # at ROCK_LIGHTEN_FROM_LEVEL and below
const ROCK_LIGHTEN_FROM_LEVEL := 2
const ROCK_LIGHTEN_PER_LEVEL := 0.1
const ROCK_LIGHTEN_MAX := 0.8
static func rock_top_color(level: int) -> Color:
	# 8a: STONE_MID at and below ROCK_LIGHTEN_FROM_LEVEL, towards STONE_LIGHT as the level rises (same steps as the old lightening).
	var t := clampf(ROCK_LIGHTEN_PER_LEVEL * float(maxi(level - ROCK_LIGHTEN_FROM_LEVEL, 0)) / (ROCK_LIGHTEN_MAX - ROCK_LIGHTEN), 0.0, 1.0)
	return Pal.STONE_MID.lerp(Pal.STONE_LIGHT, t)
## Colour of the cliff face below a cell of that biome (meadow: grass lip, as the slab wall's top band).
static func face_color(biome: int) -> Color:
	match biome:
		FOREST:
			return Pal.FOLIAGE_MID
		ROCK:
			return Pal.STONE_DARK
		_:
			return grass_lip_color()
static func soil_color() -> Color:
	return Pal.ROCK_DARK
## Map background: the palette's PANEL pulled 30% towards ACCENT. A light blue in the family
## of the battle backdrop (0.70, 0.80, 0.90), built only from palette colours.
static func sea_color() -> Color:
	return Palette.PANEL.lerp(Palette.ACCENT, 0.3)
## --- water (overworld_terrain.gd) ---
## Water top: the palette's ACCENT blue darkened by this share. Darker than the meadow and the sand, and more
## saturated than both, so it survives the PS1 colour-level quantization. Keep the blue channel well ahead of green.
const WATER_DARKEN := 0.4
## Side face of a water block (a step down the river): the water colour darkened by this share.
const WATER_SIDE_DARKEN := 0.35
## Bank lip: the palette's PANEL white pulled this far towards ACCENT. Lighter than every ground colour and than the water.
const BANK_LIP_TINT := 0.15
## Width of the lip strip along the top edge of a bank block that faces water (overworld units, 1 = one block).
const BANK_LIP_WIDTH := 0.18
## The strip sits this far above the block top, under the road tiles (road_lift 0.01), so neither z-fights.
const BANK_LIP_LIFT := 0.005
## Flat top colour of a water cell. The terrain draws it unshaded with no baked light and no checker.
static func water_color() -> Color:
	return Palette.ACCENT.darkened(WATER_DARKEN)   # your overworld_palette.gd has no WATER_MID
static func water_side_color() -> Color:
	return water_color().darkened(WATER_SIDE_DARKEN)   # no WATER_DARK in your palette
## Light shoreline colour of a bank block (the strip on its top edge and its face turned to the water).
static func bank_lip_color() -> Color:
	return Palette.PANEL.lerp(Palette.ACCENT, BANK_LIP_TINT)   # no FOAM_DARK in your palette
## Road tile colour: the battle's sand block (height_2) top colour.
static func road_color() -> Color:
	return TerrainTiles.TILES[2]["color"]
## A road the player can take: the battle's blue "where you can walk" highlight laid over the sand tile,
## with the highlight's own alpha, the way the battle draws it.
static func road_option_color() -> Color:
	var hl: Color = REACH_TINT
	return road_color().lerp(Color(hl.r, hl.g, hl.b), hl.a)
## A road already walked: the palette's dark "spent" gray (the battle's movement-preview colour) over the sand.
static func road_walked_color() -> Color:
	return road_color().lerp(Palette.SPENT_PREVIEW, 0.6)
# --- Island mask + base height (step 2a, scripts/world/overworld_island.gd). The generator sees only a grid size and a seed. ---
## true = OverworldTerrain.build makes the land from OverworldIsland (needs OverworldVoxel.PARITY_VOXEL_TERRAIN); false = old coast + hills.
const ISLAND_ENABLED := true
const ISLAND_SALT := 0x15A4D
## Long axis (X, the layer axis) : short axis (Z) of the island ellipse.
const ISLAND_ASPECT := 2.0
## Share of the half grid size the plain ellipse reaches. The rest is room for warp, lobes and ragged coast (no land on the grid border).
const ISLAND_FILL := 0.74
## Caller sizing only (OverworldTerrain): ellipse half-width = FIT * half of the extent it must cover.
const ISLAND_FIT := 1.55
## Domain warp of the sample position, as a share of the ellipse radius; noise frequency in cells.
const ISLAND_WARP_AMP := 0.10
const ISLAND_WARP_FREQ := 0.030
## Lobes: radius limit = 1 + AMP * noise on the unit circle (RADIUS = how far round the noise field the angle walks, more = more lobes).
const ISLAND_LOBE_AMP := 0.12
const ISLAND_LOBE_RADIUS := 1.1
## Ragged rim: fine noise added to the distance, in ellipse radii; frequency in cells.
const ISLAND_RAG_AMP := 0.05
const ISLAND_RAG_FREQ := 0.10
## Cleanup rounds (thin cells peeled, one piece kept, holes filled) before giving up.
const ISLAND_CLEAN_ROUNDS := 10
## Heights are voxels above the level-0 plane. BASE_H = lowland, CONT_RISE = extra inland on the broad continental swell.
const ISLAND_BASE_H := 4
const ISLAND_CONT_RISE := 2.0
const ISLAND_CONT_FALLOFF := 14.0     # cells from the coast over which the swell builds up
## Rolling hills: fbm noise (0..1) between FROM and TO becomes 0..AMP voxels on top of the base, no hills in the outer COAST_CALM cells.
const ISLAND_HILL_FREQ := 0.045
const ISLAND_HILL_OCTAVES := 3
const ISLAND_HILL_FROM := 0.40
const ISLAND_HILL_TO := 0.78
const ISLAND_HILL_AMP := 22.0
const ISLAND_COAST_CALM := 3.0
## Terrace steps: every step between two neighbouring terraces is STEP_MIN..STEP_MAX voxels (seeded), TERRACES of them, vertical faces only.
const ISLAND_STEP_MIN := 3
const ISLAND_STEP_MAX := 6
const ISLAND_TERRACES := 5
const ISLAND_SMOOTH_PASSES := 2       # 3x3 mode filter on the terrace index
const ISLAND_MIN_TERRACE_CELLS := 14  # a flat patch smaller than this joins its neighbour
## Debug: true = voxel terrain tops (and walls) coloured by height (blue low, red high) instead of biome colours.
const ISLAND_DEBUG_RAMP := false
const ISLAND_RAMP_MAX_H := 30

# --- step 2b: mesas + regions (overworld_mesas.gd) ---
const MESA_SALT := 0x3E5A7
const MESA_COUNT_MIN := 2
const MESA_COUNT_MAX := 4
const MESA_RISE_MIN := 8              # voxels above the lowland (terrace 0)
const MESA_RISE_MAX := 14
const MESA_RX_FRAC := 0.09            # mesa half-width as a share of the island box width
const MESA_RZ_FRAC := 0.15            # mesa half-depth as a share of the island box depth
const MESA_MIN_R := 5.0               # cells
const MESA_WARP_AMP := 0.18
const MESA_WARP_FREQ := 0.05
const MESA_RAG_AMP := 0.06
const MESA_COAST_MARGIN := 3          # cells between a mesa and the sea
const MESA_GAP := 7                   # cells between two mesas (the river valley)
const MESA_TRIES := 60                # centre candidates per mesa and attempt
const MESA_MIN_FILL := 0.6            # share of the nominal ellipse that must survive the clip
const MESA_VALLEY_R := 5              # ground this close to a mesa is lowland
const MESA_VALLEY_TERRACE := 0        # terrace index of the lowland
const MESA_OVER_HILL := 3             # a mesa top is at least this far above the highest hill
const MESA_LEDGE_W := 2               # ledge width in cells
const MESA_LEDGE_DROP_MIN := 3
const MESA_LEDGE_DROP_MAX := 5
const MESA_LEDGE_ARC := 0.75          # radians
const MESA_LEDGE_MAX := 2
const REGION_DEEP_FOREST := 0
const REGION_CLIFF_TERRACES := 1
const REGION_RIVER_VALLEY := 2
const REGION_LAVENDER_GROVE := 3
const REGION_VILLAGE_BASIN := 4
const REGION_RUINED_HILL := 5
const REGION_KEY_NAMES: Array[String] = ["DEEP_FOREST", "CLIFF_TERRACES", "RIVER_VALLEY", "LAVENDER_GROVE", "VILLAGE_BASIN", "RUINED_HILL"]
const REGION_KIND_NAMES: Array = [
	["THE DARK WOOD", "HOLLOW PINES", "THE TANGLE"],
	["THE STEPS", "PEACH TERRACES", "CLAYFALL LEDGES"],
	["THE WINDING DALE", "BLUE REACH", "SILVERRUN"],
	["LAVENDER GROVE", "BLOSSOM VEIL", "THE PINK GLADE"],
	["HEARTHVALE", "THE LOW FIELDS", "MARKET BASIN"],
	["THE BROKEN KEEP", "FALLEN CROWN", "GREY SPIRES"],
]
const REGION_COUNT_MIN := 6
const REGION_COUNT_MAX := 9
const REGION_TRIES := 400             # sampled land cells per centre
const REGION_SPACING_W := 0.6         # score per cell of distance to the nearest centre ...
const REGION_SPACING_CAP := 40.0      # ... up to this many cells
const REGION_JITTER := 4.0
const REGION_WARP_AMP := 4.0          # cells, border wobble
const REGION_WARP_FREQ := 0.05
const REGION_BIAS := 8.0
const REGION_MESA_PENALTY := 40.0     # other kinds on a mesa
const REGION_RUIN_LOW_PENALTY := 25.0 # RUINED_HILL off a mesa
## Debug view: terrain top colour = region colour (mesa cells lightened). ISLAND_DEBUG_RAMP wins when both are on.
const ISLAND_DEBUG_REGIONS := false
const REGION_COLORS: Array[Color] = [
	Color("2f7d4f"), Color("e08a4a"), Color("4aa3e0"), Color("b07ad8"), Color("e0c84a"), Color("8a8a95"),
]
