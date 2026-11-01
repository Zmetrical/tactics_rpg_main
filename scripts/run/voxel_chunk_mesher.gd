class_name VoxelChunkMesher
extends RefCounted
## Chunk mesher, no nodes. 16x16 columns per chunk, full height.
## Hidden-face culling: face emitted only when neighbour voxel (via world, so
## across chunk borders too) is AIR. One ArrayMesh, one surface per chunk.
## Vertex colour = palette colour * face shade, then optional hook (8b AO / 8c shadow).
## Step 7c: faces of WATER / FALL / FOAM voxels carry UV.x = anim_kind() (1 / 2 / 3) so the chunk shader can animate them. A chunk with none of
## them gets no UV array at all (nothing extra in memory); the geometry and the colours are identical either way.

const CHUNK := OverworldVoxel.CHUNK_SIZE

## Face order: +Y, -Y, +X, -X, +Z, -Z. Corners clockwise seen from outside.
const FACE_NORMALS: Array[Vector3i] = [
	Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(1, 0, 0),
	Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1),
]
const FACE_CORNERS: Array = [
	[Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(1, 1, 1), Vector3(0, 1, 1)],
	[Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(1, 0, 0)],
	[Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)],
	[Vector3(0, 0, 0), Vector3(0, 1, 0), Vector3(0, 1, 1), Vector3(0, 0, 1)],
	[Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(1, 1, 1), Vector3(1, 0, 1)],
	[Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(0, 1, 0)],
]

## Hook: Callable(world, x, y, z, face, corner, color) -> Color. Empty = none.
var vertex_color_hook: Callable = Callable()
## Per-face base colour: Callable(x, y, z, face, material) -> Color. Replaces palette colour * face shade
## (step 1c parity: terrain colours come from per-cell data). Empty = palette. The hook above still runs after it.
var face_color_fn: Callable = Callable()
## Skip the -Y face of every column's lowest solid voxel (y = 0, or the leading AIR run's end, step 3b): nobody sees the
## underside of the island from above.
var cull_floor := false
## Column fast path, used while the world has no edits (and, per column, away from VoxelWorld.mark_complex columns): faces come from column heights, interior voxels are never
## visited. Same mesh as the slow path (the test compares triangle counts).
var use_fast_path := true
## Merge coplanar same-colour faces (OverworldVoxel.GREEDY_MESH). Same colours and coverage, fewer triangles; off while vertex_color_hook is set.
var greedy := OverworldVoxel.GREEDY_MESH
var last_triangles: int = 0
var last_ms: float = 0.0
## Surface arrays of the last build_arrays(), [] when the chunk is empty.
var last_arrays: Array = []

var _use_hook := false
var _s := 1.0
var _uvs := PackedVector2Array()   # step 7c: filled lazily, stays empty while the chunk has no animated face
# Greedy: faces wait in planes until the chunk is done. Plane key = face * 65536 + slice (y for +-Y, local x for +-X, local z for +-Z);
# value = PackedInt32Array of (u, v, colour id) triples, u / v the in-plane cell (see _queue_face).
var _merge := false
var _planes := {}
var _col_ids := {}                 # Color -> id (1-based)
var _cols: Array[Color] = [Color()]
var _cx0 := 0
var _cz0 := 0


## Step 7c: animation class of a material, written to UV.x. 0 = none, 1 = WATER, 2 = FALL, 3 = FOAM.
static func anim_kind(m: int) -> float:
	if m == OverworldVoxel.WATER:
		return 1.0
	if m == OverworldVoxel.FALL:
		return 2.0
	if m == OverworldVoxel.FOAM:
		return 3.0
	return 0.0


static func chunk_counts(world: VoxelWorld) -> Vector2i:
	return Vector2i(ceili(float(world.size_x) / CHUNK), ceili(float(world.size_z) / CHUNK))


## Chunks whose mesh changes when voxel (x, z) changes: own + border neighbours.
static func chunks_touching(x: int, z: int) -> Array[Vector2i]:
	var cx := x / CHUNK
	var cz := z / CHUNK
	var out: Array[Vector2i] = [Vector2i(cx, cz)]
	if x % CHUNK == 0 and cx > 0:
		out.append(Vector2i(cx - 1, cz))
	if x % CHUNK == CHUNK - 1:
		out.append(Vector2i(cx + 1, cz))
	if z % CHUNK == 0 and cz > 0:
		out.append(Vector2i(cx, cz - 1))
	if z % CHUNK == CHUNK - 1:
		out.append(Vector2i(cx, cz + 1))
	return out


## Returns mesh (no surface when chunk empty). Sets last_triangles, last_ms.
func build(world: VoxelWorld, cx: int, cz: int) -> ArrayMesh:
	build_arrays(world, cx, cz)
	return mesh_from(last_arrays)


## A new mesher with the same settings (hooks, culling, fast path). The build state is per mesher, so one per worker thread.
func copy_settings() -> VoxelChunkMesher:
	var m := VoxelChunkMesher.new()
	m.vertex_color_hook = vertex_color_hook
	m.face_color_fn = face_color_fn
	m.cull_floor = cull_floor
	m.use_fast_path = use_fast_path
	m.greedy = greedy
	return m


## Mesh with one surface from `arrays`, no surface when empty. Main thread (it talks to the RenderingServer).
static func mesh_from(arrays: Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if not arrays.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## The geometry of chunk (cx, cz) into last_arrays (no RenderingServer calls: safe on a worker thread while the world is not edited).
## Sets last_triangles, last_ms.
func build_arrays(world: VoxelWorld, cx: int, cz: int) -> void:
	var t0 := Time.get_ticks_usec()
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	_s = OverworldVoxel.VOXEL_SIZE
	_use_hook = vertex_color_hook.is_valid()
	_uvs = PackedVector2Array()
	var fast := use_fast_path and world.edit_count() == 0
	var x0 := cx * CHUNK
	var z0 := cz * CHUNK
	_merge = greedy and not _use_hook
	_planes = {}
	_col_ids = {}
	_cols = [Color()]
	_cx0 = x0
	_cz0 = z0
	for x in range(x0, mini(x0 + CHUNK, world.size_x)):
		for z in range(z0, mini(z0 + CHUNK, world.size_z)):
			if fast and not world.near_complex(x, z):
				_column_fast(world, x, z, verts, normals, colors, indices)
			else:
				_column_slow(world, x, z, verts, normals, colors, indices)
	if _merge:
		_flush_planes(verts, normals, colors, indices)
	last_arrays = []
	if not verts.is_empty():
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_INDEX] = indices
		if not _uvs.is_empty():
			_uvs.resize(verts.size())
			arrays[Mesh.ARRAY_TEX_UV] = _uvs
		last_arrays = arrays
	last_triangles = indices.size() / 3
	last_ms = (Time.get_ticks_usec() - t0) / 1000.0


func _column_slow(world: VoxelWorld, x: int, z: int, verts: PackedVector3Array, normals: PackedVector3Array,
		colors: PackedColorArray, indices: PackedInt32Array) -> void:
	for y in world.column_top_bound(x, z):
		var m := world.get_voxel(x, y, z)
		if m == VoxelWorld.AIR:
			continue
		for f in 6:
			if cull_floor and f == 1 and y == world.floor_at(x, z):
				continue
			var n := FACE_NORMALS[f]
			if world.get_voxel(x + n.x, y + n.y, z + n.z) != VoxelWorld.AIR:
				continue
			_emit(world, x, y, z, f, m, verts, normals, colors, indices)


func _column_fast(world: VoxelWorld, x: int, z: int, verts: PackedVector3Array, normals: PackedVector3Array,
		colors: PackedColorArray, indices: PackedInt32Array) -> void:
	var h := world.ground_height_at(x, z)
	if h == 0:
		return
	var lo := world.floor_at(x, z)   # step 3b: solid is [lo, h); lo > 0 under a floating underside
	if lo >= h:
		return
	var runs := world.column_runs(x, z)
	_emit(world, x, h - 1, z, 0, runs[runs.size() - 2], verts, normals, colors, indices)
	if not cull_floor:
		_emit(world, x, lo, z, 1, runs[2] if runs[0] == VoxelWorld.AIR else runs[0], verts, normals, colors, indices)
	for f in range(2, 6):
		var n := FACE_NORMALS[f]
		var hn := world.ground_height_at(x + n.x, z + n.z)
		var ln := world.floor_at(x + n.x, z + n.z)
		if hn <= ln:   # neighbour column empty: the whole side is open
			_emit_side(world, x, z, f, runs, lo, h, verts, normals, colors, indices)
			continue
		if ln > lo:   # open below the neighbour's floor
			_emit_side(world, x, z, f, runs, lo, mini(ln, h), verts, normals, colors, indices)
		if hn < h:   # open above the neighbour's top
			_emit_side(world, x, z, f, runs, maxi(hn, lo), h, verts, normals, colors, indices)


## Side faces (face f) of the solid voxels y in [from_y, to_y) of column (x, z), by run material.
func _emit_side(world: VoxelWorld, x: int, z: int, f: int, runs: PackedInt32Array, from_y: int, to_y: int, verts: PackedVector3Array,
		normals: PackedVector3Array, colors: PackedColorArray, indices: PackedInt32Array) -> void:
	var acc := 0
	for i in range(0, runs.size(), 2):
		var top := acc + runs[i + 1]
		if runs[i] != VoxelWorld.AIR:
			for y in range(maxi(acc, from_y), mini(top, to_y)):
				_emit(world, x, y, z, f, runs[i], verts, normals, colors, indices)
		acc = top
		if acc >= to_y:
			break


func _emit(world: VoxelWorld, x: int, y: int, z: int, f: int, m: int, verts: PackedVector3Array,
		normals: PackedVector3Array, colors: PackedColorArray, indices: PackedInt32Array) -> void:
	var col: Color
	if face_color_fn.is_valid():
		col = face_color_fn.call(x, y, z, f, m)
	else:
		var base: Color = OverworldVoxel.COLORS[m]
		var shade := OverworldVoxel.FACE_SHADE[f]
		col = Color(base.r * shade, base.g * shade, base.b * shade, base.a)
	var kind := anim_kind(m)
	if _merge and kind == 0.0:
		_queue_face(x, y, z, f, col)
		return
	var n := Vector3(FACE_NORMALS[f])
	var vi := verts.size()
	if kind > 0.0:
		_uvs.resize(vi)
		for c in 4:
			_uvs.push_back(Vector2(kind, 0.0))
	elif not _uvs.is_empty():
		_uvs.resize(vi + 4)
	var corners: Array = FACE_CORNERS[f]
	var origin := Vector3(x, y, z)
	for c in 4:
		var cc := col
		if _use_hook:
			cc = vertex_color_hook.call(world, x, y, z, f, c, col)
		verts.append((origin + (corners[c] as Vector3)) * _s)
		normals.append(n)
		colors.append(cc)
	indices.append_array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3])


## Greedy: records face f of voxel (x, y, z) with colour `col` in its plane.
func _queue_face(x: int, y: int, z: int, f: int, col: Color) -> void:
	var id: int = _col_ids.get(col, 0)
	if id == 0:
		id = _cols.size()
		_cols.append(col)
		_col_ids[col] = id
	var slice: int
	var u: int
	var v: int
	if f < 2:
		slice = y
		u = x - _cx0
		v = z - _cz0
	elif f < 4:
		slice = x - _cx0
		u = z - _cz0
		v = y
	else:
		slice = z - _cz0
		u = x - _cx0
		v = y
	var key := f * 65536 + slice
	var arr: PackedInt32Array = _planes.get(key, PackedInt32Array())
	arr.append(u)
	arr.append(v)
	arr.append(id)
	_planes[key] = arr   # packed arrays are values: store the grown copy back


## Greedy: every plane, in key order, as maximal rectangles of one colour (a run along u, grown along v while the rows match).
@warning_ignore("integer_division")
func _flush_planes(verts: PackedVector3Array, normals: PackedVector3Array, colors: PackedColorArray, indices: PackedInt32Array) -> void:
	var keys := _planes.keys()
	keys.sort()
	for key: int in keys:
		var f := key / 65536
		var slice := key % 65536
		var arr: PackedInt32Array = _planes[key]
		var u0 := 1 << 30
		var v0 := 1 << 30
		var u1 := -1
		var v1 := -1
		for i in range(0, arr.size(), 3):
			u0 = mini(u0, arr[i])
			u1 = maxi(u1, arr[i])
			v0 = mini(v0, arr[i + 1])
			v1 = maxi(v1, arr[i + 1])
		var w := u1 - u0 + 1
		var h := v1 - v0 + 1
		var grid := PackedInt32Array()
		grid.resize(w * h)
		for i in range(0, arr.size(), 3):
			grid[(arr[i + 1] - v0) * w + (arr[i] - u0)] = arr[i + 2]
		for gv in h:
			var row := gv * w
			var gu := 0
			while gu < w:
				var id := grid[row + gu]
				if id == 0:
					gu += 1
					continue
				var rw := 1
				while gu + rw < w and grid[row + gu + rw] == id:
					rw += 1
				var rh := 1
				var grow := true
				while grow and gv + rh < h:
					var r2 := (gv + rh) * w + gu
					for k in rw:
						if grid[r2 + k] != id:
							grow = false
							break
					if grow:
						rh += 1
				for dv in rh:
					var r3 := (gv + dv) * w + gu
					for k in rw:
						grid[r3 + k] = 0
				var u := u0 + gu
				var v := v0 + gv
				var origin: Vector3
				var size: Vector3
				if f < 2:
					origin = Vector3(_cx0 + u, slice, _cz0 + v)
					size = Vector3(rw, 1, rh)
				elif f < 4:
					origin = Vector3(_cx0 + slice, v, _cz0 + u)
					size = Vector3(1, rh, rw)
				else:
					origin = Vector3(_cx0 + u, v, _cz0 + slice)
					size = Vector3(rw, rh, 1)
				_quad(f, origin, size, _cols[id], verts, normals, colors, indices)
				gu += rw


## One quad: face f of the box origin .. origin + size (voxel units), one colour, no animation.
func _quad(f: int, origin: Vector3, size: Vector3, col: Color, verts: PackedVector3Array, normals: PackedVector3Array,
		colors: PackedColorArray, indices: PackedInt32Array) -> void:
	var n := Vector3(FACE_NORMALS[f])
	var vi := verts.size()
	if not _uvs.is_empty():
		_uvs.resize(vi + 4)
	var corners: Array = FACE_CORNERS[f]
	for c in 4:
		verts.append((origin + (corners[c] as Vector3) * size) * _s)
		normals.append(n)
		colors.append(col)
	indices.append_array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3])
