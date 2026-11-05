extends RefCounted
## Step 3c: waterfalls. Pure logic (RefCounted), no nodes, no class_name (use preload). Input: the island arrays after water (2c)
## and the underside (3b). Output: per river that reaches the rim, a thin sheet of FALL voxels in the sea columns next to the rim
## face, with a FOAM pile (and a little spray) at its lower end. OverworldVoxelTerrain writes the columns into the VoxelWorld.
## Sheet: starts at the water surface of the river's last cell (flush with it), 1 voxel thick, as wide as the river where it
## leaves the island (trimmed to FALL_MAX_VOX), runs down past the lowest rim floor of its columns by a seeded tail, ragged end.
## Direction: the river's last step if that cell is sea, else the first sea neighbour of the mouth cell (+X, -X, +Z, -Z).
## `cols` is flat, stride 5: [vx, vz, y_lo, foam_h, fall_h], sorted by (vx, vz). Column runs, bottom-up: AIR y_lo, FOAM foam_h,
## FALL fall_h. y_lo is a voxel y in the world (plane = base_vox). Deterministic: integer hashes of voxel coords + WfStyle.SALT,
## a river order fixed by the island, no global random. Tunables: data/world/overworld_waterfall.gd.
const WfStyle = preload("res://data/world/overworld_waterfall.gd")

const STRIDE := 5
## Same order as OverworldVoxelTerrain.FACE_DIR 2..5.
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var falls: Array[Dictionary] = []   # {river, cell, dir, lat_lo, lat_hi, top_y, bottom_y, row_z, foam, length}
var cols := PackedInt32Array()
var fall_voxels := 0
var foam_voxels := 0
var build_ms := 0.0

var _nx := 0
var _nz := 0
var _cv := 4
var _base := 0
var _land := PackedByteArray()
var _heights := PackedInt32Array()
var _water := PackedByteArray()
var _kind := PackedByteArray()
var _under = null
var _entries := {}   # Vector2i(vx, vz) -> [y_lo, foam_h, fall_h]


## land / water / water_kind: per cell, row-major (iz * nx + ix). heights: heights_vox per cell. rivers: OverworldIsland.rivers.
## under: the underside profile (overworld_underside.gd) or null.
static func build(land: PackedByteArray, nx: int, nz: int, cell_vox: int, base_vox: int, heights: PackedInt32Array,
		water: PackedByteArray, water_kind: PackedByteArray, rivers: Array, under) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var w = (load("res://scripts/world/overworld_waterfall.gd") as GDScript).new()
	w._setup(land, nx, nz, cell_vox, base_vox, heights, water, water_kind, rivers, under)
	w.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return w


func _setup(land: PackedByteArray, nx: int, nz: int, cell_vox: int, base_vox: int, heights: PackedInt32Array,
		water: PackedByteArray, water_kind: PackedByteArray, rivers: Array, under) -> void:
	_nx = nx
	_nz = nz
	_cv = cell_vox
	_base = base_vox
	_land = land
	_heights = heights
	_water = water
	_kind = water_kind
	_under = under
	if not WfStyle.WATERFALLS_ENABLED or heights.is_empty():
		return
	assert(WfStyle.FALL_THICK_VOX >= 1 and WfStyle.FALL_THICK_VOX <= _cv, "FALL_THICK_VOX must fit in one cell")
	for rv in rivers:
		var river: Dictionary = rv
		if bool(river.get("reaches_rim", false)):
			_make_fall(river)
	for f in falls:
		_add_spray(f)
	_flatten()


func _is_sea(ix: int, iz: int) -> bool:
	return ix >= 0 and iz >= 0 and ix < _nx and iz < _nz and _land[iz * _nx + ix] == 0


func _fall_cell_ok(ix: int, iz: int, dir: Vector2i) -> bool:
	if ix < 0 or iz < 0 or ix >= _nx or iz >= _nz:
		return false
	var i := iz * _nx + ix
	return _land[i] == 1 and _water[i] == 1 and _kind[i] == 1 and _is_sea(ix + dir.x, iz + dir.y)


## Rim floor (voxel y of the lowest solid voxel, strands not counted) of land voxel column (vx, vz).
func _rim_floor(vx: int, vz: int) -> int:
	if _under == null or _under.depth.is_empty():
		return 0
	return maxi(_base - int(_under.depth[vx * _under.size_z + vz]), 0)


@warning_ignore("integer_division")
func _make_fall(river: Dictionary) -> void:
	var mouth: int = river["mouth"]
	var path: PackedInt32Array = river["path"]
	var mx := mouth % _nx
	var mz := mouth / _nx
	if _water[mouth] == 0:
		return
	var dir := Vector2i.ZERO
	if path.size() >= 2:
		var prev: int = path[path.size() - 2]
		var step := Vector2i(mx - prev % _nx, mz - prev / _nx)
		if absi(step.x) + absi(step.y) == 1 and _is_sea(mx + step.x, mz + step.y):
			dir = step
	if dir == Vector2i.ZERO:
		for d in DIRS:
			if _is_sea(mx + d.x, mz + d.y):
				dir = d
				break
	if dir == Vector2i.ZERO:
		return
	# Run of river cells along the rim, perpendicular to dir, through the mouth cell.
	var p := Vector2i(absi(dir.y), absi(dir.x))
	var lo_k := 0
	var hi_k := 0
	while -lo_k < WfStyle.FALL_RUN_MAX_CELLS and _fall_cell_ok(mx + p.x * (lo_k - 1), mz + p.y * (lo_k - 1), dir):
		lo_k -= 1
	while hi_k < WfStyle.FALL_RUN_MAX_CELLS and _fall_cell_ok(mx + p.x * (hi_k + 1), mz + p.y * (hi_k + 1), dir):
		hi_k += 1
	var m_lat := mx if p.x != 0 else mz
	var lat_lo := (m_lat + lo_k) * _cv
	var lat_hi := (m_lat + hi_k + 1) * _cv
	if lat_hi - lat_lo > WfStyle.FALL_MAX_VOX:
		lat_lo += (lat_hi - lat_lo - WfStyle.FALL_MAX_VOX) / 2
		lat_hi = lat_lo + WfStyle.FALL_MAX_VOX
	# Per lateral voxel: water top (exclusive y) of the river cell behind it and the rim floor of its land column.
	var tops: Array[int] = []
	var floor_min := 1 << 30
	for l in range(lat_lo, lat_hi):
		var k := l / _cv - m_lat
		var cx := mx + p.x * k
		var cz := mz + p.y * k
		tops.append(_base + _heights[cz * _nx + cx])
		var rx := l
		var rz := l
		if dir.x != 0:
			rx = mx * _cv + (_cv - 1 if dir.x > 0 else 0)
		else:
			rz = mz * _cv + (_cv - 1 if dir.y > 0 else 0)
		floor_min = mini(floor_min, _rim_floor(rx, rz))
	var rng := RandomNumberGenerator.new()
	rng.seed = (mouth * 7919) ^ WfStyle.SALT
	var tail := rng.randi_range(WfStyle.TAIL_MIN, WfStyle.TAIL_MAX)
	var bottom0 := maxi(floor_min - tail, 0)
	var top_max := 0
	for t in tops:
		top_max = maxi(top_max, t)
	if top_max - bottom0 < WfStyle.FALL_MIN_VOX:
		return
	# Sheet columns.
	var bottoms: Array[int] = []
	var row_z := 0
	for li in lat_hi - lat_lo:
		var l := lat_lo + li
		var yb := maxi(bottom0 - int(_hash(l, mouth, 3) % (WfStyle.TAIL_JITTER + 1)), 0)
		yb = mini(yb, tops[li] - 1)
		bottoms.append(yb)
	for li in lat_hi - lat_lo:
		var l := lat_lo + li
		var h := _foam_height(0, 0, l, 0)
		h = maxi(h, 1)
		var fall_h := tops[li] - bottoms[li] - h
		if fall_h < 0:
			h = tops[li] - bottoms[li]
			fall_h = 0
		for t in WfStyle.FALL_THICK_VOX:
			var c := _sea_col(mx, mz, dir, l, t)
			if c.x < 0:
				continue
			if t == 0 and li == (lat_hi - lat_lo) / 2:
				row_z = c.y
			_put(c, bottoms[li], h, fall_h)
	# Foam pile around the foot of the sheet.
	for lp in range(lat_lo - WfStyle.FOAM_SPREAD, lat_hi + WfStyle.FOAM_SPREAD):
		var dlat := maxi(maxi(lat_lo - lp, lp - (lat_hi - 1)), 0)
		var yb: int = bottoms[clampi(lp - lat_lo, 0, bottoms.size() - 1)]
		for o in WfStyle.FOAM_OUT + 1:
			var h := _foam_height(dlat, o, lp, 1)
			if h <= 0:
				continue
			var c := _sea_col(mx, mz, dir, lp, o)
			if c.x < 0 or _entries.has(c):
				continue
			_put(c, yb, h, 0)
	falls.append({
		"river": int(river["index"]), "cell": mouth, "dir": dir, "lat_lo": lat_lo, "lat_hi": lat_hi,
		"top_y": top_max, "bottom_y": bottom0, "row_z": row_z, "length": top_max - bottom0,
		"mx": mx, "mz": mz, "foam": 0,
	})


## Pile height at lateral distance `dlat` beside the sheet and `o` voxels out from it; 0 = none.
func _foam_height(dlat: int, o: int, lat: int, salt: int) -> int:
	var h := WfStyle.FOAM_H_MAX - maxi(dlat, o)
	if _hash(lat, o, 11 + salt) % 100 < WfStyle.FOAM_JITTER_PCT:
		h -= 1
	return h


## Sea voxel column `out` voxels out from the rim face of cell (mx, mz) towards dir, at lateral voxel `lat`.
## Vector2i(-1, -1) when it is outside the grid or not a sea column.
func _sea_col(mx: int, mz: int, dir: Vector2i, lat: int, out: int) -> Vector2i:
	var vx := lat
	var vz := lat
	if dir.x != 0:
		vz = lat
		vx = (mx + dir.x) * _cv + out if dir.x > 0 else (mx + dir.x) * _cv + (_cv - 1 - out)
	else:
		vx = lat
		vz = (mz + dir.y) * _cv + out if dir.y > 0 else (mz + dir.y) * _cv + (_cv - 1 - out)
	if vx < 0 or vz < 0 or vx >= _nx * _cv or vz >= _nz * _cv:
		return Vector2i(-1, -1)
	@warning_ignore("integer_division")
	if not _is_sea(vx / _cv, vz / _cv):
		return Vector2i(-1, -1)
	return Vector2i(vx, vz)


func _put(c: Vector2i, y_lo: int, foam_h: int, fall_h: int) -> void:
	if _entries.has(c):
		return
	_entries[c] = [y_lo, foam_h, fall_h]


## A few loose foam voxels above and around the pile.
func _add_spray(f: Dictionary) -> void:
	var dir: Vector2i = f["dir"]
	var mx: int = f["mx"]
	var mz: int = f["mz"]
	var chance := roundi(WfStyle.SPRAY_CHANCE * 1000.0)
	var made := 0
	for lp in range(int(f["lat_lo"]) - WfStyle.FOAM_SPREAD - 1, int(f["lat_hi"]) + WfStyle.FOAM_SPREAD + 1):
		for o in WfStyle.FOAM_OUT + 2:
			if made >= WfStyle.SPRAY_MAX:
				return
			var r := _hash(lp, o, 29)
			if r % 1000 >= chance:
				continue
			var c := _sea_col(mx, mz, dir, lp, o)
			if c.x < 0 or _entries.has(c):
				continue
			var y: int = int(f["bottom_y"]) + WfStyle.FOAM_H_MAX + 1 + (r / 1000) % (WfStyle.SPRAY_RISE_MAX + 1)
			_entries[c] = [y, 1, 0]
			made += 1


func _flatten() -> void:
	var keys: Array = _entries.keys()
	keys.sort()
	cols.clear()
	for k: Vector2i in keys:
		var e: Array = _entries[k]
		cols.append_array(PackedInt32Array([k.x, k.y, e[0], e[1], e[2]]))
		fall_voxels += int(e[2])
		foam_voxels += int(e[1])
	for f in falls:
		f["foam"] = foam_voxels


## Deterministic integer hash of 2 ints + a salt, 0 .. 0x7fffffff.
static func _hash(a: int, b: int, c: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ WfStyle.SALT) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff


## true when voxel column (vx, vz) is a sheet / foam / spray column of this plan (tests skip them like loose rocks).
func has_column(vx: int, vz: int) -> bool:
	return _entries.has(Vector2i(vx, vz))


func content_hash() -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(cols.to_byte_array())
	var flat := PackedInt32Array()
	for f in falls:
		var d: Vector2i = f["dir"]
		flat.append_array(PackedInt32Array([int(f["river"]), int(f["cell"]), d.x, d.y, int(f["lat_lo"]), int(f["lat_hi"]),
				int(f["top_y"]), int(f["bottom_y"]), int(f["row_z"])]))
	ctx.update(flat.to_byte_array())
	return ctx.finish().hex_encode()


func print_summary() -> void:
	print("waterfalls: %d, %d sheet voxels, %d foam voxels, %d columns, %.1f ms, hash %s" % [
			falls.size(), fall_voxels, foam_voxels, cols.size() / STRIDE, build_ms, content_hash().substr(0, 12)])
