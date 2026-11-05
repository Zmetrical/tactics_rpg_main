class_name OverworldVoxelTerrain
extends RefCounted
## Step 1c parity adapter: OverworldTerrain.Terrain data -> VoxelWorld + per-face colours that reproduce the old slab mesh.
## Scale: 1 cell = CELL_VOX voxels per side, 1 height level = LEVEL_VOX voxels, so VOXEL_SIZE 0.25 gives cubes
## (cell 1.0 / 0.25 = 4, Stage3D.STEP 0.5 / 0.25 = 2). Voxel y = 0 is the slab bottom (world y = -slab_depth).
## Voxel (0, 0, 0) is the corner of cell (x0, z0): world (x0 - 0.5, -slab_depth, z0 - 0.5). See `origin`.
## Colours: face_color() is the VoxelChunkMesher.face_color_fn. Same rules as the old mesh in overworld_terrain.gd:
## lit top (checker, rock by level), unlit water top, two-band wall (lip, soil) on faces to non-land,
## one-band step to a lower neighbour (shore colour when that neighbour is water), baked left / right light.
## Step 2c: top material per cell comes from the terrain's `surface` (GRASS / STONE / WATER) when it has one; a STONE top
## takes the rock colour. Every column with a lower neighbour (or the sea) gets a CLAY run under its top voxel, as tall as
## the exposed face above the level-0 plane: cliff faces are peach clay (WaterStyle.CLAY_COLOR), the lip voxel keeps the top colour.
## Step 3a: island cliff faces and the rim take banded strata (StrataStyle: 3 close tones, bands 2-4 voxels thick by absolute
## voxel height, wobbled by seeded noise). The top voxel row of a cliff / rim face is a grass lip. Ledges: at most one per cell, a
## LEDGE_DEPTH strip lowered out of the cell's outer columns, grass top, some back-row columns carry a BUSH voxel. Ledge columns
## differ from the cell height, so tests skip cells where has_ledge(ix, iz). StrataStyle.STRATA_ENABLED / LEDGES_ENABLED = false
## restore the 2c look.
## Step 3b: island columns start with an AIR run, so the body hangs from the plane down to a tapered, ragged bottom (UnderStyle,
## scripts/world/overworld_underside.gd): brown ROCK in 3 tones by depth, dark ROOT strands hanging from the rim, a few loose ROCK
## voxels floating in the sea columns beside it. base_vox = depth of the lowest strand; terrain meta min.y follows it.
## UnderStyle.UNDERSIDE_ENABLED = false restores the 3a look (flat soil skirt).
## Step 3c: every river that reaches the rim falls as a thin FALL sheet in the sea columns beside the rim face, with a FOAM pile at its
## foot (scripts/world/overworld_waterfall.gd, tunables data/world/overworld_waterfall.gd). Columns are written like the loose rocks, so the
## mesher fast path stays on. slice_color() = colour of a cut face for the cross-section debug view (scripts/world/debug/overworld_slice.gd).
## WfStyle.WATERFALLS_ENABLED = false restores the 3b look.
## Debug: WaterStyle.DEBUG_WATER = true shows rivers / ponds / land only.
## Step 4c: the terrain may carry flat_wall / flat_no_ledge (OverworldFlatten). A cell in flat_wall (cut by more than 1 voxel) shows the faces of
## higher neighbours onto it as a stone retaining wall (FlatStyle.WALL_COLORS, two courses); a cell in flat_no_ledge never carries a ledge, so a
## platform and its wall stay clean. ledge_cells(t) predicts has_ledge() for a terrain without building the world (the sites need it first).
## Step 5b: the terrain may carry meta "path_plan" (OverworldPathVox). Its columns are rewritten after the ledges: top voxel ROAD / TRAIL (tan,
## painted, never raised), higher ground cut down to the stair floor (the untouched columns beside it are the trench side walls: banded clay,
## grass lip on top), lower ground built up with ROAD / TRAIL voxels where a stair climbs onto a platform. Cells a path runs through carve no
## ledge. face_color() gives ROAD / TRAIL treads a light tan, risers and sides the face light darkened; PathCfg.* in data/world/overworld_paths.gd.
## Step 5c-2: a plan column flagged tunnel keeps the ground above the floor as a roof: floor voxel (ROAD / TRAIL), PathCfg.TUNNEL_HEAD AIR voxels,
## then the original voxels up to the old top. The column is marked complex (AIR gap), like a bridge deck.
## Step 5c-1: the terrain may carry meta "bridge_plan" (OverworldBridges). Its voxels are written after the paths: a PLANK deck over the water with
## WOOD rails and posts (road), FORD stepping stones just above the water (trail). Columns with a deck hold an AIR gap between the water and the
## deck: they are marked complex (VoxelWorld.mark_complex), so only those columns and their neighbours use the mesher slow path.
## Step 6c2: the terrain may carry meta "stamp_plan" (OverworldStamp). Applied after the bridges: its voxels replace what the column holds at their y
## (prefab foundations replace ground, walls and roofs sit on the platform, stone skirts over filled sides), a column with an AIR gap under a roof is
## marked complex, then its paint columns take ROAD / TRAIL on the top voxel. Stamped voxels (y at or above the column's first stamped y) are coloured
## by _stamp_color (StampCfg.TONES; ROAD / TRAIL keep the path colours). StampCfg.ENABLED = false: no plan is built, the 6b look stays.
## Not identical: the bank strip (0.18 wide in the old mesh) becomes the outer voxel row (0.25), lip band 0.3 -> 1 voxel.
const Style = preload("res://data/world/overworld_style.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const WaterStyle = preload("res://data/world/overworld_water.gd")
const StrataStyle = preload("res://data/world/overworld_strata.gd")
const UnderStyle = preload("res://data/world/overworld_underside.gd")
const UndersideScript = preload("res://scripts/world/overworld_underside.gd")
const WfStyle = preload("res://data/world/overworld_waterfall.gd")
const FlatStyle = preload("res://data/world/overworld_flatten.gd")
const WaterfallScript = preload("res://scripts/world/overworld_waterfall.gd")
const PathCfg = preload("res://data/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")
const BridgeCfg = preload("res://data/world/overworld_bridges.gd")
const BridgesScript = preload("res://scripts/world/overworld_bridges.gd")
const StampCfg = preload("res://data/world/overworld_stamp.gd")
const StampScript = preload("res://scripts/world/overworld_stamp.gd")
const CastleCfg = preload("res://data/world/overworld_castle_cfg.gd")
## Cell step per face index (+Y, -Y, +X, -X, +Z, -Z); only 2..5 are read.
const FACE_DIR: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
var world: VoxelWorld
## Position of voxel (0, 0, 0) in terrain space: put the VoxelChunkView here.
var origin := Vector3.ZERO
var cell_vox := 4
var level_vox := 2
var base_vox := 12    # voxels below level 0
var lip_vox := 1
var build_ms := 0.0
var ledge_count := 0
var bush_count := 0
var under = null                 # step 3b: underside profile (overworld_underside.gd), island mode only
var _under_on := false           # underside drawn (island mode + UNDERSIDE_ENABLED)
var waterfalls = null            # step 3c: waterfall plan (overworld_waterfall.gd), island mode only
var path_plan = null             # step 5b: OverworldPathVox from the terrain meta "path_plan", island mode only
var path_voxels := 0             # step 5b: columns rewritten by the plan
var path_fill := 0               # step 5b: ... of which built up (fill)
var path_tunnel := 0             # step 5c-2: ... of which tunnel columns (roof kept)
var bridge_plan = null           # step 5c-1: OverworldBridges from the terrain meta "bridge_plan", island mode only
var bridge_voxels := 0           # step 5c-1: voxels written by the plan
var bridge_clipped := 0          # step 5c-1: planned voxels skipped (column empty or voxel already solid)
var stamp_plan = null            # step 6c2: OverworldStamp from the terrain meta "stamp_plan", island mode only
var stamp_voxels := 0            # step 6c2: voxels written by the plan
var stamp_clipped := 0           # step 6c2: planned voxels skipped (column empty)
var stamp_painted := 0           # step 6c2: connector columns painted
var _parity_shift := 0   # x0 + z0: the old checker is posmod(x0 + ix + z0 + iz, 2)
var _wx0 := 0            # world cell of index 0 (Style.grass_alt reads world cells, GRASS_PATTERN)
var _wz0 := 0
var _nx := 1
var _nz := 1
var _levels := PackedInt32Array()
var _hvox := PackedInt32Array()   # island mode (step 2a): exact top height in voxels per cell; empty = levels * level_vox
var _face_light: Array[float] = []   # per face index, for the height-ramp debug view
var _region_kinds := PackedByteArray()   # island mode (step 2b), debug colours only
var _mesa_ids := PackedByteArray()
var _biomes := PackedByteArray()
var _water := PackedByteArray()
var _water_kind := PackedByteArray()   # island mode (step 2c), debug colours only
var _surface := PackedByteArray()      # island mode (step 2c): top material per cell, empty = old rule (water / rock biome / grass)
var _land := PackedByteArray()
var _top_cache: Dictionary = {}   # key -> lit top Color
var _ledge := PackedInt32Array()       # step 3a: per voxel column (x * size_z + z) ledge top y (exclusive), 0 = none
var _ledge_cells := PackedByteArray()  # step 3a: per cell, 1 = cell carries a ledge
var _pcol := PackedInt32Array()        # step 5b: per voxel column (x * size_z + z) path floor y (exclusive top, voxels from the slab bottom), 0 = none
var _proad := PackedInt32Array()       # per voxel column: path_plan road index + 1, 0 = no path (road outlines)
var _road_link := {}                   # Vector2i(road a, road b) -> true: the two roads share a room (no seam where they meet)
var _pcell := PackedByteArray()        # step 5b: per cell, 1 = a path runs through it (no ledge)
var _road_top: Array = []              # step 5b: [material 0 ROAD / 1 TRAIL][0 base / 1 speckle] -> lit top Color
var _road_side: Array = []             # step 5b: [material][face] -> Color
var _plank_top: Array = []             # step 5c-1: [0 base / 1 speckle] -> lit deck top Color
var _plank_side: Array = []            # step 5c-1: [face] -> Color
var _rail_col: Array = []              # step 5c-1: [face] -> Color
var _ford_top: Array = []              # step 5c-1: [tone] -> lit Color
var _ford_side: Array = []             # step 5c-1: [face][tone] -> Color
var _stamp_lo := PackedInt32Array()    # step 6c2: per voxel column (x * size_z + z) lowest stamped y (absolute), 0 = none
var _stamp_tone: Dictionary = {}       # step 6c2: material -> [face][tone] -> Color
var _castle_cols := PackedByteArray()  # castle: per voxel column, 1 = castle voxels (stamp_plan.castle_cols); empty = no castle
var _castle_tone: Dictionary = {}      # castle: material -> [face][tone] -> Color (CastleCfg.TONES)
var _pass_cols := PackedByteArray()    # mountain pass elite: per voxel column, 1 = its voxels (stamp_plan.pass_cols); empty = none
var _pass_tone: Dictionary = {}        # mountain pass elite: material -> [face][tone] -> Color (StampCfg.PASS_TONES; ROCK = grass tops)
var _wall := PackedByteArray()         # step 4c: per cell, 1 = cut by more than 1 voxel (stone retaining wall on faces onto it)
var _no_ledge := PackedByteArray()     # step 4c: per cell, 1 = no ledge may be carved
var _wall_tone: Array = []             # step 4c: [face][course] -> Color
var _band_tone := PackedByteArray()    # step 3a: tone index per absolute voxel y
var _wobble: FastNoiseLite
var _strata: Array = []           # [face][tone] -> Color
var _grass_lip: Array = []        # [face] -> Color
var _bush_col: Array = []         # [face] -> Color
var _rivers: Array = []           # step 3c: OverworldIsland.rivers
var _fall_tone: Array = []        # [face][tone] -> Color, step 3c FALL sheet
var _foam_tone: Array = []        # [face][tone] -> Color, step 3c FOAM
var _under_tone: Array = []       # [face][tone] -> Color, step 3b ROCK below the plane
var _root_tone: Array = []        # [face][tone] -> Color, step 3b ROOT strands
var _water_top := Color.WHITE
var _bank_top := Color.WHITE
var _lip: Array = []              # [face][biome] -> Color
var _soil: Array = []             # [face] -> Color
var _clay: Array = []             # [face] -> Color
var _water_side: Array = []       # [face] -> Color
var _shore: Array = []            # [face] -> Color
## `style` defaults to Style.GRASSLAND, like OverworldTerrain.build.
static func build(t: Object, style: Dictionary = {}) -> OverworldVoxelTerrain:
	var t0 := Time.get_ticks_usec()
	var r := OverworldVoxelTerrain.new()
	r._setup(t, style if not style.is_empty() else Style.GRASSLAND)
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r
func _setup(t: Object, s: Dictionary) -> void:
	var vs := OverworldVoxel.VOXEL_SIZE
	cell_vox = roundi(1.0 / vs)
	level_vox = roundi(Stage3D.STEP / vs)
	base_vox = roundi(float(s["slab_depth"]) / vs)
	lip_vox = maxi(roundi(float(s["slab_lip"]) / vs), 1)
	assert(is_equal_approx(cell_vox * vs, 1.0) and is_equal_approx(level_vox * vs, Stage3D.STEP), "VOXEL_SIZE must divide 1.0 and Stage3D.STEP")
	_nx = t.nx
	_nz = t.nz
	_levels = t.levels
	if "heights_vox" in t and t.heights_vox.size() == t.nx * t.nz:
		_hvox = t.heights_vox
	if "region_kinds" in t and t.region_kinds.size() == t.nx * t.nz:
		_region_kinds = t.region_kinds
		_mesa_ids = t.mesa_ids
	_biomes = t.biomes
	_water = t.water
	if "surface" in t and t.surface.size() == t.nx * t.nz:
		_surface = t.surface
	if "water_kind" in t and t.water_kind.size() == t.nx * t.nz:
		_water_kind = t.water_kind
	if "rivers" in t:
		_rivers = t.rivers
	if "flat_wall" in t and t.flat_wall.size() == t.nx * t.nz:
		_wall = t.flat_wall
	if "flat_no_ledge" in t and t.flat_no_ledge.size() == t.nx * t.nz:
		_no_ledge = t.flat_no_ledge
	_land = t.land
	if not _hvox.is_empty() and t.has_meta("path_plan"):
		var plan: Variant = t.get_meta("path_plan")
		if plan != null and (plan as RefCounted).get("nx") == t.nx and (plan as RefCounted).get("nz") == t.nz:
			path_plan = plan
			_pcell = path_plan.cell_mask
	if not _hvox.is_empty() and path_plan != null and t.has_meta("bridge_plan"):
		var bp: Variant = t.get_meta("bridge_plan")
		if bp != null and (bp as RefCounted).get("nx") == t.nx and (bp as RefCounted).get("nz") == t.nz:
			bridge_plan = bp
	if not _hvox.is_empty() and t.has_meta("stamp_plan"):
		var sp: Variant = t.get_meta("stamp_plan")
		if sp != null and (sp as RefCounted).get("nx") == t.nx and (sp as RefCounted).get("nz") == t.nz:
			stamp_plan = sp
			if "castle_cols" in sp and (sp.castle_cols as PackedByteArray).size() == t.nx * t.nz * cell_vox * cell_vox:
				_castle_cols = sp.castle_cols
			if "pass_cols" in sp and (sp.pass_cols as PackedByteArray).size() == t.nx * t.nz * cell_vox * cell_vox:
				_pass_cols = sp.pass_cols
	_parity_shift = t.x0 + t.z0
	_wx0 = t.x0
	_wz0 = t.z0
	if not _hvox.is_empty():
		if "underside" in t and t.underside != null:
			under = t.underside
		else:
			under = UndersideScript.build(t.land, t.nx, t.nz, cell_vox, base_vox)
		base_vox = under.base_vox
		_under_on = under.enabled
	origin = Vector3(t.x0 - 0.5, -float(base_vox) * vs, t.z0 - 0.5)
	_init_colors()
	world = VoxelWorld.new(_nx * cell_vox, _nz * cell_vox, OverworldVoxel.MAX_HEIGHT, PackedStringArray(OverworldVoxel.MATERIAL_KEYS))
	for iz in _nz:
		for ix in _nx:
			var i := iz * _nx + ix
			if _land[i] == 0:
				continue
			var h := _top_y(i)
			var top := OverworldVoxel.WATER if _water[i] == 1 else (OverworldVoxel.STONE if _biomes[i] == Style.ROCK else OverworldVoxel.GRASS)
			if not _surface.is_empty():
				top = _surface[i]
			var clay := 0
			if not _hvox.is_empty() and _water[i] == 0:
				clay = maxi(_exposed(ix, iz) - lip_vox, 0)
			for dx in cell_vox:
				for dz in cell_vox:
					var vx := ix * cell_vox + dx
					var vz := iz * cell_vox + dz
					world.set_column(vx, vz, _column_runs(vx, vz, h - 1 - clay, clay, top))
	if _strata_on() and StrataStyle.LEDGES_ENABLED:
		_carve_ledges()
	if path_plan != null:
		_apply_paths()
	if bridge_plan != null:
		_apply_bridges()
	if stamp_plan != null:
		_apply_stamps()
	if under != null:
		_place_rocks()
	_place_waterfalls()
## Bottom-up runs of land column (vx, vz): [AIR to the underside floor, ROOT strand, ROCK to body_top, CLAY, top voxel].
## Without an underside (legacy mode) the column starts at y = 0 as before.
func _column_runs(vx: int, vz: int, body_top: int, clay: int, top: int) -> PackedInt32Array:
	if under == null:
		return PackedInt32Array([OverworldVoxel.ROCK, body_top, OverworldVoxel.CLAY, clay, top, 1])
	var k: int = vx * under.size_z + vz
	var strand: int = under.strand[k]
	var lead: int = base_vox - under.depth[k]
	return PackedInt32Array([OverworldVoxel.AIR, lead - strand, OverworldVoxel.ROOT, strand,
			OverworldVoxel.ROCK, body_top - lead, OverworldVoxel.CLAY, clay, top, 1])
## Step 3b: loose rock voxels floating in sea columns beside the island.
func _place_rocks() -> void:
	var rocks: PackedInt32Array = under.rocks
	for i in range(0, rocks.size(), 4):
		world.set_column(rocks[i], rocks[i + 1], PackedInt32Array([OverworldVoxel.AIR, base_vox - rocks[i + 2], OverworldVoxel.ROCK, rocks[i + 3]]))
## Step 3c: waterfall sheets + foam in sea columns next to the rim. A column that already holds a voxel (loose rock) is kept.
func _place_waterfalls() -> void:
	if _hvox.is_empty() or _water_kind.is_empty() or _rivers.is_empty():
		return
	waterfalls = WaterfallScript.build(_land, _nx, _nz, cell_vox, base_vox, _hvox, _water, _water_kind, _rivers, under)
	var cols: PackedInt32Array = waterfalls.cols
	for k in range(0, cols.size(), WaterfallScript.STRIDE):
		var vx := cols[k]
		var vz := cols[k + 1]
		if world.ground_height_at(vx, vz) > 0:
			continue
		var runs := PackedInt32Array([OverworldVoxel.AIR, cols[k + 2], OverworldVoxel.FOAM, cols[k + 3]])
		if cols[k + 4] > 0:
			runs.append_array(PackedInt32Array([OverworldVoxel.FALL, cols[k + 4]]))
		world.set_column(vx, vz, runs)
## Voxel rows (z) that hold land: Vector2i(first, last). Vector2i(0, -1) when there is none.
func land_rows() -> Vector2i:
	var lo := _nz
	var hi := -1
	for iz in _nz:
		for ix in _nx:
			if _land[iz * _nx + ix] == 1:
				lo = mini(lo, iz)
				hi = maxi(hi, iz)
				break
	if hi < 0:
		return Vector2i(0, -1)
	return Vector2i(lo * cell_vox, hi * cell_vox + cell_vox - 1)
## Colour of the +Z face of voxel (x, y, z) when the world is cut through row z (cross-section view). Same palette as the outside:
## clay = strata, rock below the plane = underside tones, rock above = soil, rest = the normal +Z face colour.
func slice_color(x: int, y: int, z: int, m: int) -> Color:
	if m == OverworldVoxel.ROOT or (m == OverworldVoxel.ROCK and y < base_vox):
		return _under_color(x, y, z, 4, m) if _under_on else _soil[4]
	if m == OverworldVoxel.ROCK:
		return _soil[4]
	if m == OverworldVoxel.CLAY:
		return _strata_color(x, y, z, 4) if _strata_on() else _clay[4]
	return face_color(x, y, z, 4, m)
## Strata, lip and ledges only exist in island mode (exact voxel heights).
func _strata_on() -> bool:
	return StrataStyle.STRATA_ENABLED and not _hvox.is_empty()
## true when cell (ix, iz) carries a ledge (its column heights differ from heights_vox).
func has_ledge(ix: int, iz: int) -> bool:
	return not _ledge_cells.is_empty() and _ledge_cells[iz * _nx + ix] == 1
## Step 4c: has_ledge() for every cell of terrain `t` (1 = a ledge would be carved), without building the world. Same rules as
## _carve_ledges (same _ledge_plan), the terrain's own flat_no_ledge cells (none before step 4c) excluded.
static func ledge_cells(t: Object) -> PackedByteArray:
	var v := OverworldVoxelTerrain.new()
	v._nx = t.nx
	v._nz = t.nz
	v._land = t.land
	v._water = t.water
	if "heights_vox" in t and t.heights_vox.size() == t.nx * t.nz:
		v._hvox = t.heights_vox
	var out := PackedByteArray()
	out.resize(t.nx * t.nz)
	if not v._strata_on() or not StrataStyle.LEDGES_ENABLED:
		return out
	if "flat_no_ledge" in t and t.flat_no_ledge.size() == t.nx * t.nz:
		v._no_ledge = t.flat_no_ledge
	for iz in t.nz:
		for ix in t.nx:
			if not v._no_ledge.is_empty() and v._no_ledge[iz * t.nx + ix] == 1:
				continue
			if not v._ledge_plan(ix, iz).is_empty():
				out[iz * t.nx + ix] = 1
	return out
## Step 3a. The ledge a cell would carry: [face, foot, lo, hi, r] (see _carve_ledges), empty when none. First face (2..5) that has a drop of
## >= LEDGE_MIN_DROP to a lower land cell or the sea plane (never towards water), passes the seeded chance and leaves room for a strip.
func _ledge_plan(ix: int, iz: int) -> PackedInt32Array:
	var i := iz * _nx + ix
	if _land[i] == 0 or _water[i] == 1:
		return PackedInt32Array()
	var h := _hvox[i]
	var chance := roundi(StrataStyle.LEDGE_CHANCE * 1000.0)
	for f in range(2, 6):
		var jx := ix + FACE_DIR[f].x
		var jz := iz + FACE_DIR[f].y
		var foot := 0
		if jx >= 0 and jz >= 0 and jx < _nx and jz < _nz and _land[jz * _nx + jx] == 1:
			if _water[jz * _nx + jx] == 1:
				continue
			foot = _hvox[jz * _nx + jx]
		if h - foot < StrataStyle.LEDGE_MIN_DROP:
			continue
		var r := _hash(ix, iz, f, StrataStyle.LEDGE_SALT)
		if r % 1000 >= chance:
			continue
		var lo := foot + StrataStyle.LEDGE_MIN_ABOVE_FOOT
		var hi := h - StrataStyle.LEDGE_MIN_BELOW_TOP
		if hi < lo:
			continue
		return PackedInt32Array([f, foot, lo, hi, r])
	return PackedInt32Array()
## Step 3a. At most one ledge per land cell: a LEDGE_DEPTH strip along one outer face whose drop (to a lower land cell, or to
## the sea plane) is >= LEDGE_MIN_DROP, never towards water. The strip's columns are rebuilt lower (grass top), back-row columns
## may take a BUSH voxel on top. Seeded only by cell coords + LEDGE_SALT: no global random.
## Step 4c: cells in _no_ledge (platform, apron, wall) are skipped.
func _carve_ledges() -> void:
	var sz := _nz * cell_vox
	_ledge.resize(_nx * cell_vox * sz)
	_ledge.fill(0)
	_ledge_cells.resize(_nx * _nz)
	_ledge_cells.fill(0)
	var bush_chance := roundi(StrataStyle.BUSH_CHANCE * 1000.0)
	for iz in _nz:
		for ix in _nx:
			var i := iz * _nx + ix
			if _land[i] == 0 or _water[i] == 1:
				continue
			if not _no_ledge.is_empty() and _no_ledge[i] == 1:
				continue
			if not _pcell.is_empty() and _pcell[i] == 1:
				continue   # step 5b: a path runs through the cell
			var plan := _ledge_plan(ix, iz)
			if plan.is_empty():
				continue
			var f := plan[0]
			var lo := plan[2]
			var hi := plan[3]
			var r := plan[4]
			var top_y := base_vox + lo + (r / 1000) % (hi - lo + 1)
			var clay := maxi(_exposed(ix, iz) - lip_vox, 0)
			var clay_start := _top_y(i) - 1 - clay
			for d in StrataStyle.LEDGE_DEPTH:
				for l in cell_vox:
					var vx := ix * cell_vox + l
					var vz := iz * cell_vox + l
					match f:
						2:
							vx = ix * cell_vox + cell_vox - 1 - d
							vz = iz * cell_vox + l
						3:
							vx = ix * cell_vox + d
							vz = iz * cell_vox + l
						4:
							vx = ix * cell_vox + l
							vz = iz * cell_vox + cell_vox - 1 - d
						_:
							vx = ix * cell_vox + l
							vz = iz * cell_vox + d
					var bush := d == StrataStyle.LEDGE_DEPTH - 1 and _hash(vx, vz, 77, StrataStyle.LEDGE_SALT) % 1000 < bush_chance
					var runs := _column_runs(vx, vz, mini(clay_start, top_y - 1), maxi(top_y - 1 - clay_start, 0), OverworldVoxel.GRASS)
					if bush:
						runs.append_array(PackedInt32Array([OverworldVoxel.BUSH, 1]))
						bush_count += 1
					world.set_column(vx, vz, runs)
					_ledge[vx * sz + vz] = top_y
			_ledge_cells[i] = 1
			ledge_count += 1
## Step 5b: rewrites the columns of the path plan (sorted by column key: deterministic). A column of a cell that carries a ledge strip is
## skipped (its height is not the cell's). Higher ground is cut down to floor - 1 and capped with one ROAD / TRAIL voxel; lower ground is
## built up with ROAD / TRAIL voxels. Columns are rewritten as runs, so the mesher fast path stays on.
func _apply_paths() -> void:
	var sz := _nz * cell_vox
	_pcol.resize(_nx * cell_vox * sz)
	_pcol.fill(0)
	_proad.resize(_pcol.size())
	_proad.fill(0)
	var ends := {}   # road index (the one in the plan columns) -> Vector2i(from_id, to_id)
	for key: Vector2i in path_plan.profiles:
		ends[int(path_plan.profiles[key]["road"])] = key
	for a: int in ends:
		for b: int in ends:
			var ea: Vector2i = ends[a]
			var eb: Vector2i = ends[b]
			if a != b and (ea.x == eb.x or ea.x == eb.y or ea.y == eb.x or ea.y == eb.y):
				_road_link[Vector2i(a, b)] = true
	var cols: PackedInt32Array = path_plan.cols
	var stride: int = PathVoxScript.STRIDE
	for k in range(0, cols.size(), stride):
		var vx := cols[k]
		var vz := cols[k + 1]
		if not _ledge.is_empty() and _ledge_at(vx, vz):
			continue
		var top := base_vox + cols[k + 2]
		var mat := cols[k + 3]
		var old_top := world.ground_height_at(vx, vz)
		var runs: PackedInt32Array
		var tunnel := PathCfg.TUNNELS_ENABLED and cols[k + 6] == 1 and old_top - top >= PathCfg.TUNNEL_HEAD + PathCfg.TUNNEL_ROOF
		if tunnel:
			var src := world.column_runs(vx, vz)
			runs = _cut_runs(src, top - 1)
			runs.append_array(PackedInt32Array([mat, 1, OverworldVoxel.AIR, PathCfg.TUNNEL_HEAD]))
			runs.append_array(_slice_runs(src, top + PathCfg.TUNNEL_HEAD, old_top))
			path_tunnel += 1
		elif top <= old_top:
			runs = _cut_runs(world.column_runs(vx, vz), top - 1)
			runs.append_array(PackedInt32Array([mat, 1]))
		else:
			runs = world.column_runs(vx, vz).duplicate()
			runs.append_array(PackedInt32Array([mat, top - old_top]))
			path_fill += 1
		world.set_column(vx, vz, runs)
		if tunnel:
			world.mark_complex(vx, vz)
		_pcol[vx * sz + vz] = top
		_proad[vx * sz + vz] = cols[k + 5] + 1
		path_voxels += 1
## Step 5c-1: writes the bridge plan (sorted by column: deterministic). Per column the voxels are appended to the runs: an AIR run up to the
## first voxel when there is a gap (a deck), then the voxels. A voxel below the column top, or a column with no ground, is skipped.
@warning_ignore("integer_division")
func _apply_bridges() -> void:
	var v: PackedInt32Array = bridge_plan.vox
	var stride: int = BridgesScript.STRIDE
	var n := v.size()
	var i := 0
	while i < n:
		var vx := v[i]
		var vz := v[i + 1]
		var j := i
		while j < n and v[j] == vx and v[j + 1] == vz:
			j += stride
		var cur := world.ground_height_at(vx, vz)
		if cur == 0:
			bridge_clipped += (j - i) / stride
			i = j
			continue
		var runs: PackedInt32Array = world.column_runs(vx, vz).duplicate()
		var gap := false
		for q in range(i, j, stride):
			var y := base_vox + v[q + 2]
			if y < cur:
				bridge_clipped += 1
				continue
			if y > cur:
				runs.append_array(PackedInt32Array([OverworldVoxel.AIR, y - cur]))
				gap = true
			runs.append_array(PackedInt32Array([v[q + 3], 1]))
			cur = y + 1
			bridge_voxels += 1
		world.set_column(vx, vz, runs)
		if gap:
			world.mark_complex(vx, vz)
		i = j
## Step 6c2: writes the stamp plan (sorted by column: deterministic). Per column the voxels from the first stamped y up to the last replace the
## old column there (ground below the first stays, ground above the last is re-appended), gaps between stamped voxels keep the old voxel or turn to
## AIR; a column left with AIR over solid is marked complex (roofs over rooms). A column with no ground is skipped. Then the paint columns: the top
## voxel takes the material unless the column is a path column, a ledge column, water, or not a plain ground top.
@warning_ignore("integer_division")
func _apply_stamps() -> void:
	var sz := _nz * cell_vox
	_stamp_lo.resize(_nx * cell_vox * sz)
	_stamp_lo.fill(0)
	var v: PackedInt32Array = stamp_plan.vox
	var stride: int = StampScript.STRIDE
	var n := v.size()
	var i := 0
	while i < n:
		var vx := v[i]
		var vz := v[i + 1]
		var j := i
		while j < n and v[j] == vx and v[j + 1] == vz:
			j += stride
		var cur := world.ground_height_at(vx, vz)
		if cur == 0:
			stamp_clipped += (j - i) / stride
			i = j
			continue
		var src := world.column_runs(vx, vz)
		var lo := base_vox + v[i + 2]
		var hi := base_vox + v[j - stride + 2]
		var start := mini(lo, cur)
		var runs := _cut_runs(src, start)
		var q := i
		for y in range(start, hi + 1):
			var m := OverworldVoxel.AIR
			if q < j and base_vox + v[q + 2] == y:
				m = v[q + 3]
				q += stride
				stamp_voxels += 1
			elif y < cur:
				m = _run_material(src, y)
			if runs.size() >= 2 and runs[runs.size() - 2] == m:
				runs[runs.size() - 1] += 1
			else:
				runs.append(m)
				runs.append(1)
		if hi + 1 < cur:
			runs.append_array(_slice_runs(src, hi + 1, cur))
		var solid := false
		var gap := false
		for r in range(0, runs.size(), 2):
			if runs[r] == OverworldVoxel.AIR:
				if solid:
					gap = true
			else:
				solid = true
		world.set_column(vx, vz, runs)
		if gap:
			world.mark_complex(vx, vz)
		_stamp_lo[vx * sz + vz] = lo
		i = j
	var p: PackedInt32Array = stamp_plan.paint
	for k in range(0, p.size(), StampScript.PAINT_STRIDE):
		var vx := p[k]
		var vz := p[k + 1]
		if not _ledge.is_empty() and _ledge_at(vx, vz):
			continue
		if not _pcol.is_empty() and _pcol[vx * sz + vz] != 0:
			continue
		var top := world.ground_height_at(vx, vz)
		if top < 1:
			continue
		var sm := world.surface_material_at(vx, vz)
		if sm != OverworldVoxel.GRASS and sm != OverworldVoxel.STONE and sm != OverworldVoxel.CLAY \
				and sm != OverworldVoxel.ROAD and sm != OverworldVoxel.TRAIL:
			continue
		var cut := _cut_runs(world.column_runs(vx, vz), top - 1)
		cut.append_array(PackedInt32Array([p[k + 2], 1]))
		world.set_column(vx, vz, cut)
		stamp_painted += 1
## Material of voxel y of the bottom-up runs (AIR above them).
static func _run_material(runs: PackedInt32Array, y: int) -> int:
	var acc := 0
	for i in range(0, runs.size(), 2):
		acc += runs[i + 1]
		if y < acc:
			return runs[i]
	return OverworldVoxel.AIR
## The voxels [from_y, to_y) of the bottom-up runs.
static func _slice_runs(runs: PackedInt32Array, from_y: int, to_y: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var acc := 0
	for i in range(0, runs.size(), 2):
		var lo := maxi(acc, from_y)
		var hi := mini(acc + runs[i + 1], to_y)
		if hi > lo:
			out.append(runs[i])
			out.append(hi - lo)
		acc += runs[i + 1]
		if acc >= to_y:
			break
	return out
## The first `keep` voxels of the bottom-up runs.
static func _cut_runs(runs: PackedInt32Array, keep: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var acc := 0
	for i in range(0, runs.size(), 2):
		if acc >= keep:
			break
		var n := mini(runs[i + 1], keep - acc)
		out.append(runs[i])
		out.append(n)
		acc += n
	return out
## Step 5b: ROAD / TRAIL face. Top: light tan, a few speckle columns. Risers and sides: the same tan darkened, lit per face.
func _path_color(x: int, y: int, z: int, f: int, m: int) -> Color:
	var k := 0 if m == OverworldVoxel.ROAD else 1
	if f == 0:
		var top: Color = _road_top[k][1 if _hash(x, z, 91, PathCfg.SALT) % 100 < PathCfg.ALT_PCT else 0]
		return top.darkened(PathCfg.OUTLINE_DARKEN) if _road_edge(x, z) else top
	return _road_side[k][f]
## Road outline: the top voxel is on the road's rim when a side neighbour is not a path, or is a path of another road that shares no room
## with this one (two roads running side by side read as two). Roads fanning out of one room merge without a seam.
func _road_edge(x: int, z: int) -> bool:
	if not PathCfg.OUTLINE_ENABLED or _proad.is_empty():
		return false
	var sz := _nz * cell_vox
	var sx := _nx * cell_vox
	var i := x * sz + z
	if i < 0 or i >= _proad.size():
		return false
	var r := _proad[i]
	if r == 0:
		return false
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var nx := x + d.x
		var nz := z + d.y
		if nx < 0 or nz < 0 or nx >= sx or nz >= sz:
			continue
		var o := _proad[nx * sz + nz]
		if o == 0:
			if PathCfg.OUTLINE_GROUND:
				return true
		elif o != r and not _road_link.has(Vector2i(r - 1, o - 1)):
			return true
	return false
## Step 6c2: colour of a stamped voxel. ROAD / TRAIL keep the path colours, WATER the river colours; a bottom face is the soil colour. The other
## materials take StampCfg.TONES: the top alternates tone by column hash (ALT_PCT), a side face by rows of COURSE_VOX voxels plus a column bit.
func _stamp_color(x: int, y: int, z: int, f: int, m: int) -> Color:
	if m == OverworldVoxel.ROAD or m == OverworldVoxel.TRAIL:
		return _path_color(x, y, z, f, m)
	if m == OverworldVoxel.WATER:
		return _water_top if f == 0 else (_soil[3] if f == 1 else _water_side[f])
	if f == 1:
		return _soil[3]
	if not _pass_cols.is_empty() and _pass_cols[x * (_nz * cell_vox) + z] == 1:
		if m == OverworldVoxel.ROCK:
			if f != 0:
				return _strata_color(x, y, z, f)   # the island's own cliff bands
			return (_pass_tone[m] as Array)[0][_hash(x, z, 53, StampCfg.SALT) & 1]
		if _pass_tone.has(m):
			var pt: Array = (_pass_tone[m] as Array)[f]
			return pt[0] if f == 0 else pt[((y / StampCfg.COURSE_VOX) + (_hash(x, z, 59, StampCfg.SALT) & 1)) % pt.size()]
	var table := _stamp_tone
	var castle := false
	if not _castle_cols.is_empty() and _castle_cols[x * (_nz * cell_vox) + z] == 1 and _castle_tone.has(m):
		table = _castle_tone
		castle = true
	if not table.has(m):
		return _lit(OverworldVoxel.COLORS[m], _face_light[f])
	var tones: Array = (table[m] as Array)[f]
	# Castle columns (owner): tops the light tone; sides in horizontal rows of COURSE_VOX, light / dark, never shifted per column (a shift
	# reads as a checker). TONE_COURSES false = one tone everywhere.
	if castle:
		if not CastleCfg.TONE_COURSES or f == 0:
			return tones[0]
		return tones[(y / StampCfg.COURSE_VOX) % tones.size()]
	var n := tones.size()
	if f == 0:
		return tones[1 % n if _hash(x, z, 53, StampCfg.SALT) % 100 < StampCfg.ALT_PCT else 0]
	return tones[((y / StampCfg.COURSE_VOX) + (_hash(x, z, 59, StampCfg.SALT) & 1)) % n]
## Step 5c-1: PLANK deck (light speckled top, darker sides and underside), WOOD rail / post, FORD stone (two grey tones).
func _bridge_color(x: int, y: int, z: int, f: int, m: int) -> Color:
	if m == OverworldVoxel.PLANK:
		if f == 0:
			return _plank_top[1 if _hash(x, z, 17, BridgeCfg.SALT) % 100 < BridgeCfg.ALT_PCT else 0]
		return _plank_side[f]
	if m == OverworldVoxel.WOOD:
		return _rail_col[f]
	var tone := _hash(x, z, 29, BridgeCfg.SALT) % BridgeCfg.FORD_COLORS.size()
	if f == 0:
		return _ford_top[tone]
	return _ford_side[f][tone]
## Step 5b: the face of voxel (x, y, z) towards a path column whose top is below it is a trench wall: grass lip on the top voxel, banded
## clay (like a cliff face) below. Returns null when the face is not one. Called for f >= 2 only.
func _path_wall_color(x: int, y: int, z: int, f: int, m: int) -> Variant:
	var sz := _nz * cell_vox
	var jx := x + FACE_DIR[f].x
	var jz := z + FACE_DIR[f].y
	if jx < 0 or jz < 0 or jx >= _nx * cell_vox or jz >= sz:
		return null
	var pf := _pcol[jx * sz + jz]
	if pf == 0 or y < pf:
		return null
	if m == OverworldVoxel.GRASS:
		return _grass_lip[f]
	if m == OverworldVoxel.BUSH:
		return _bush_col[f]
	return _strata_color(x, y, z, f) if _strata_on() else _clay[f]
## Deterministic integer hash of 3 ints + salt, 0 .. 0x7fffffff.
static func _hash(a: int, b: int, c: int, salt: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ salt) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff
func _ledge_at(x: int, z: int) -> bool:
	var sz := _nz * cell_vox
	if x < 0 or z < 0 or x >= _nx * cell_vox or z >= sz:
		return false
	return _ledge[x * sz + z] != 0
## Banded cliff colour for face f of voxel (x, y, z): tone by absolute height, edge wobbled per column.
func _strata_color(x: int, y: int, z: int, f: int) -> Color:
	var yy := clampi(y + roundi(_wobble.get_noise_2d(x, z) * StrataStyle.WOBBLE_VOX), 0, _band_tone.size() - 1)
	return _strata[f][_band_tone[yy]]
## Step 3b colour: ROCK below the plane = 3 brown tones by depth (noise-ragged bands), ROOT = 2 dark tones by column hash.
func _under_color(x: int, y: int, z: int, f: int, m: int) -> Color:
	if m == OverworldVoxel.ROOT:
		return _root_tone[f][_hash(x, z, 5, UnderStyle.SALT) & 1]
	var n := UnderStyle.TONES.size()
	var frac := float(base_vox - y) / float(maxi(under.max_depth, 1))
	var u := frac * n + _wobble.get_noise_2d(x, z) * UnderStyle.TONE_JITTER
	return _under_tone[f][clampi(floori(u), 0, n - 1)]
## Faces of / next to a ledge column (voxel level; the cell-level rules below do not know the strip).
func _ledge_side(x: int, y: int, z: int, f: int, m: int, bi: int) -> Color:
	if m == OverworldVoxel.BUSH:
		return _bush_col[f]
	if m == OverworldVoxel.GRASS:
		return _grass_lip[f]
	if m == OverworldVoxel.STONE:
		return _lip[f][Style.ROCK]
	if m == OverworldVoxel.WATER:
		return _water_side[f]
	if y >= base_vox:
		return _strata_color(x, y, z, f)
	return _soil[f]
## Step 3c: sheet = light blue streaks, flush top face = river surface; foam = near white.
func _fall_color(x: int, y: int, z: int, f: int) -> Color:
	if f == 0:
		return _water_top
	var n := WfStyle.FALL_TONES.size()
	var r := _hash(x, z, 41, WfStyle.SALT)
	if r % 100 >= WfStyle.FALL_STREAK_PCT:
		return _fall_tone[f][0]
	var step: int = (y + (r / 100) % WfStyle.FALL_STREAK_PERIOD) / WfStyle.FALL_STREAK_PERIOD
	return _fall_tone[f][1 + step % (n - 1)]
func _foam_color(x: int, y: int, z: int, f: int) -> Color:
	return _foam_tone[f][_hash(x, z + y * 31, 43, WfStyle.SALT) % WfStyle.FOAM_TONES.size()]
## VoxelChunkMesher.face_color_fn.
func face_color(x: int, y: int, z: int, f: int, m: int) -> Color:
	if m == OverworldVoxel.FALL:
		return _fall_color(x, y, z, f)
	if m == OverworldVoxel.FOAM:
		return _foam_color(x, y, z, f)
	if not _stamp_lo.is_empty():
		var sl := _stamp_lo[x * (_nz * cell_vox) + z]
		if sl != 0 and y >= sl:
			return _stamp_color(x, y, z, f, m)
	if m == OverworldVoxel.PLANK or m == OverworldVoxel.WOOD or m == OverworldVoxel.FORD:
		return _bridge_color(x, y, z, f, m)
	var ix := x / cell_vox
	var iz := z / cell_vox
	var i := iz * _nx + ix
	var wet := _water[i] == 1
	if Style.ISLAND_DEBUG_RAMP and not _hvox.is_empty() and _land[i] == 1:
		return _lit(OverworldIsland.ramp_color(_hvox[i]), _face_light[f])
	if Style.ISLAND_DEBUG_REGIONS and not _region_kinds.is_empty() and _land[i] == 1:
		var rc: Color = Style.REGION_COLORS[_region_kinds[i]]
		if _mesa_ids[i] != 0:
			rc = rc.lerp(Color.WHITE, 0.45)
		return _lit(rc, _face_light[f])
	if WaterStyle.DEBUG_WATER and _land[i] == 1:
		return _lit(_debug_water_color(i), _face_light[f])
	if m == OverworldVoxel.ROAD or m == OverworldVoxel.TRAIL:
		return _path_color(x, y, z, f, m)
	if f >= 2 and not _pcol.is_empty():
		var wc: Variant = _path_wall_color(x, y, z, f, m)
		if wc != null:
			return wc
	# A stone top takes the rock colours (top and lip); everything else its cell biome.
	if _under_on and (m == OverworldVoxel.ROOT or (m == OverworldVoxel.ROCK and y < base_vox)):
		return _under_color(x, y, z, f, m)
	var bi: int = Style.ROCK if m == OverworldVoxel.STONE else _biomes[i]
	if m == OverworldVoxel.BUSH:
		return _bush_col[f]
	if f >= 2 and not _ledge.is_empty() and (_ledge_at(x, z) or _ledge_at(x + FACE_DIR[f].x, z + FACE_DIR[f].y)):
		return _ledge_side(x, y, z, f, m, bi)
	if f == 0:
		if wet:
			return _water_top
		var level := _levels[i]
		var alt := Style.grass_alt(ix + _wx0, iz + _wz0)
		var key := (bi * 2 + (1 if alt else 0)) * 64 + level
		var c: Variant = _top_cache.get(key)
		if c == null:
			c = _lit(Style.top_color(bi, alt, level), Style.LIGHT_TOP)
			_top_cache[key] = c
		return c
	if f == 1:
		return _soil[3]
	var d := FACE_DIR[f]
	var jx := ix + d.x
	var jz := iz + d.y
	if jx < 0 or jz < 0 or jx >= _nx or jz >= _nz or _land[jz * _nx + jx] == 0:
		# Slab edge: lip band on top, soil below.
		if y >= _top_y(i) - lip_vox:
			if wet:
				return _water_side[f]
			return _grass_lip[f] if m == OverworldVoxel.GRASS and _strata_on() else _lip[f][bi]
		if m == OverworldVoxel.CLAY:
			return _strata_color(x, y, z, f) if _strata_on() else _clay[f]
		return _soil[f]
	if wet:
		return _water_side[f]
	if not _hvox.is_empty() and _hvox[i] - _hvox[jz * _nx + jx] > lip_vox:
		if y < _top_y(i) - lip_vox:
			if not _wall.is_empty() and _wall[jz * _nx + jx] == 1:
				return _wall_tone[f][(y / FlatStyle.WALL_COURSE_VOX) % FlatStyle.WALL_COLORS.size()]   # step 4c: stone retaining wall onto a cut platform
			return _strata_color(x, y, z, f) if _strata_on() else _clay[f]   # island cliff: lip band on top, banded peach clay below
		if m == OverworldVoxel.GRASS and _strata_on():
			return _grass_lip[f]
	return _lip[f][bi]
## Top of cell i in voxels from the slab bottom.
func _top_y(i: int) -> int:
	return base_vox + (_hvox[i] if not _hvox.is_empty() else _levels[i] * level_vox)
## Height (voxels above the level-0 plane) of the exposed cliff face of cell (ix, iz): the biggest drop to a land neighbour,
## or the whole height above the plane towards the sea. 0 = no exposed face.
func _exposed(ix: int, iz: int) -> int:
	var h := _hvox[iz * _nx + ix]
	var e := 0
	for f in range(2, 6):
		var jx := ix + FACE_DIR[f].x
		var jz := iz + FACE_DIR[f].y
		if jx < 0 or jz < 0 or jx >= _nx or jz >= _nz or _land[jz * _nx + jx] == 0:
			e = maxi(e, h)
		else:
			e = maxi(e, h - _hvox[jz * _nx + jx])
	return e
func _debug_water_color(i: int) -> Color:
	if not _water_kind.is_empty():
		if _water_kind[i] == 1:
			return WaterStyle.DEBUG_RIVER_COLOR
		if _water_kind[i] == 2:
			return WaterStyle.DEBUG_POND_COLOR
	if not _mesa_ids.is_empty() and _mesa_ids[i] != 0:
		return WaterStyle.DEBUG_MESA_COLOR
	return WaterStyle.DEBUG_LAND_COLOR
func _wet_at(ix: int, iz: int) -> bool:
	if ix < 0 or iz < 0 or ix >= _nx or iz >= _nz:
		return false
	return _water[iz * _nx + ix] == 1
func _init_colors() -> void:
	var yaw := deg_to_rad(Stage3D.CAM_START_YAW + Style.VIEW_YAW_OFFSET)
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	_water_top = Style.water_color()
	_bank_top = _lit(Style.bank_lip_color(), Style.LIGHT_TOP)
	var soil := Style.soil_color()
	var wside := Style.water_side_color()
	var bank := Style.bank_lip_color()
	_face_light.resize(6)
	_lip.resize(6)
	_soil.resize(6)
	_water_side.resize(6)
	_shore.resize(6)
	_clay.resize(6)
	_wall_tone.resize(6)
	_strata.resize(6)
	_grass_lip.resize(6)
	_bush_col.resize(6)
	_under_tone.resize(6)
	_root_tone.resize(6)
	_fall_tone.resize(6)
	_foam_tone.resize(6)
	_init_strata()
	_road_top = []
	_road_side = []
	var road_tones: Array = [[PathCfg.ROAD_TOP_COLOR, PathCfg.ROAD_ALT_COLOR], [PathCfg.TRAIL_TOP_COLOR, PathCfg.TRAIL_ALT_COLOR]]
	for tones: Array in road_tones:
		_road_top.append([_lit(tones[0], Style.LIGHT_TOP), _lit(tones[1], Style.LIGHT_TOP)])
		_road_side.append([])
		(_road_side[_road_side.size() - 1] as Array).resize(6)
	_plank_top = [_lit(BridgeCfg.PLANK_TOP_COLOR, Style.LIGHT_TOP), _lit(BridgeCfg.PLANK_ALT_COLOR, Style.LIGHT_TOP)]
	_plank_side.resize(6)
	_rail_col.resize(6)
	_ford_top = []
	for fc in BridgeCfg.FORD_COLORS:
		_ford_top.append(_lit(fc, Style.LIGHT_TOP))
	_ford_side.resize(6)
	for f in 6:
		var light := Style.LIGHT_RIGHT
		if f >= 2:
			var out := Vector3(FACE_DIR[f].x, 0, FACE_DIR[f].y)
			light = Style.LIGHT_LEFT if out.dot(right) < 0.0 else Style.LIGHT_RIGHT
		_face_light[f] = Style.LIGHT_TOP if f == 0 else (1.0 if f == 1 else light)
		var per_biome: Array = []
		for b in 3:
			per_biome.append(_lit(Style.face_color(b), light))
		_lip[f] = per_biome
		_soil[f] = _lit(soil, light)
		_clay[f] = _lit(WaterStyle.CLAY_COLOR, light)
		var wt: Array = []
		for c in FlatStyle.WALL_COLORS:
			wt.append(_lit(c, light))
		_wall_tone[f] = wt
		var tones: Array = []
		for t in StrataStyle.TONES:
			tones.append(_lit(t, _face_light[f]))
		_strata[f] = tones
		_grass_lip[f] = _lit(Style.grass_top_color().lightened(StrataStyle.LIP_LIGHTEN), _face_light[f])
		_bush_col[f] = _lit(StrataStyle.BUSH_COLOR, _face_light[f])
		var ut: Array = []
		for c in UnderStyle.TONES:
			ut.append(_lit(c, _face_light[f]))
		_under_tone[f] = ut
		var rt: Array = []
		for c in UnderStyle.ROOT_TONES:
			rt.append(_lit(c, _face_light[f]))
		_root_tone[f] = rt
		var ft: Array = []
		for c in WfStyle.FALL_TONES:
			ft.append(_lit(c, _face_light[f]))
		_fall_tone[f] = ft
		var fm: Array = []
		for c in WfStyle.FOAM_TONES:
			fm.append(_lit(c, _face_light[f]))
		_foam_tone[f] = fm
		_plank_side[f] = _lit(BridgeCfg.PLANK_SIDE_COLOR, _face_light[f])
		_rail_col[f] = _lit(BridgeCfg.RAIL_COLOR, _face_light[f])
		var fs: Array = []
		for fc in BridgeCfg.FORD_COLORS:
			fs.append(_lit((fc as Color).darkened(PathCfg.SIDE_DARKEN), _face_light[f]))
		_ford_side[f] = fs
		_water_side[f] = _lit(wside, light)
		_shore[f] = _lit(bank, light)
		for rk in 2:
			(_road_side[rk] as Array)[f] = _lit((road_tones[rk][0] as Color).darkened(PathCfg.SIDE_DARKEN), _face_light[f])
	_stamp_tone = {}
	for sm: int in StampCfg.TONES:
		var per_face: Array = []
		for f in 6:
			var list: Array = []
			for c: Color in StampCfg.TONES[sm]:
				list.append(_lit(c, _face_light[f]))
			per_face.append(list)
		_stamp_tone[sm] = per_face
	_pass_tone = {}
	var pass_src: Dictionary = StampCfg.PASS_TONES.duplicate()
	pass_src[OverworldVoxel.ROCK] = StampCfg.PASS_ROCK_TOP   # tops only; ROCK sides take _strata_color
	for pm: int in pass_src:
		var pf: Array = []
		for f in 6:
			var plist: Array = []
			for c: Color in pass_src[pm]:
				plist.append(_lit(c, _face_light[f]))
			pf.append(plist)
		_pass_tone[pm] = pf
	_castle_tone = {}
	for cm: int in CastleCfg.TONES:
		var cf: Array = []
		for f in 6:
			var list2: Array = []
			for c: Color in CastleCfg.TONES[cm]:
				list2.append(_lit(c, _face_light[f]))
			cf.append(list2)
		_castle_tone[cm] = cf
static func _lit(col: Color, f: float) -> Color:
	return Color(col.r * f, col.g * f, col.b * f, col.a)
## Tone index per absolute voxel y: bands BAND_MIN .. BAND_MAX thick, tone differs from the band below. Local rng, fixed salt.
func _init_strata() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = StrataStyle.STRATA_SALT
	var n := OverworldVoxel.MAX_HEIGHT + 8
	_band_tone.resize(n)
	var y := 0
	var tone := 1
	while y < n:
		var th := rng.randi_range(StrataStyle.BAND_MIN, StrataStyle.BAND_MAX)
		for k in mini(th, n - y):
			_band_tone[y + k] = tone
		y += th
		tone = (tone + 1 + rng.randi_range(0, StrataStyle.TONES.size() - 2)) % StrataStyle.TONES.size()
	_wobble = FastNoiseLite.new()
	_wobble.seed = StrataStyle.STRATA_SALT
	_wobble.frequency = StrataStyle.WOBBLE_FREQ
	_wobble.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
