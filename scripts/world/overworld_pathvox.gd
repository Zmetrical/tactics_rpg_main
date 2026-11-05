extends RefCounted
## Step 5b: roads, trails and stairs as voxel columns. Pure logic (RefCounted), no nodes, no class_name (use preload / load). No random numbers.
## Input: the flattened island terrain (heights_vox, land, water), the routed paths (OverworldPaths result, step 5a) and the layout of the
## placed sites (rooms = footprints). Output: a column plan the voxel terrain applies (OverworldVoxelTerrain reads it from the terrain meta
## "path_plan"), a floor height per path voxel (tokens follow it), and a flat ribbon mesh per road for the reachable / walked tint.
## Scale: 1 cell = cell_vox voxels (4), heights are voxels above the sea plane (heights_vox).
## Per road, along the path one voxel at a time (index k = cell_index * cell_vox + j):
##   T[k]   terrain height of the path cell (bridge cells: no constraint, footprint cells: the platform height).
##   H[k]   floor height of the path: the highest 1-Lipschitz profile (|H[k+1] - H[k]| <= 1, i.e. 1 voxel per step) that stays <= T. A rise
##          of R voxels between two cells is therefore a stair of R steps cut into the HIGHER ground, one voxel run per voxel rise.
##   fill   where the profile has to climb onto a site platform the approach does not reach, it is built up (<= FILL_MAX over the terrain).
##   landing after every LANDING_EVERY steps of a climb a flat run of LANDING_LEN voxels, as far as the upper plateau has room (the stair
##          then ends later along the path, never earlier; footprints and bridges are never touched).
## Columns: a width x width voxel square around the centre of every path cell (width = ROAD_WIDTH_VOX / TRAIL_WIDTH_VOX), so the strip has the
## width and corners fill. A column is part of the path only when its cell is land, dry, outside every footprint and as high as the path
## cell it belongs to (clipped at cliffs, banks and platforms). It takes the floor height of the voxel of the path it is nearest to. A column
## already taken by an earlier road keeps that road (roads are routed first, so a trail never overwrites a road).
## Step 5c-2: a path voxel within the reach of a KIND_LONG step (rise + landings + TUNNEL_REACH_EXTRA voxels either side of the cell boundary) whose
## column has at least TUNNEL_HEAD + TUNNEL_ROOF voxels of ground above the floor is a tunnel column (flag in the plan): the voxel terrain carves
## TUNNEL_HEAD air voxels above the floor and keeps the ground above as the roof.
## Plan format: cols = PackedInt32Array, STRIDE ints per column, sorted by column key: vx, vz, floor_h (voxels above the plane), material,
## terrain_h, road index, tunnel flag (0 / 1). cell_mask = 1 for every cell a path runs through (the voxel terrain carves no ledge there).
const Cfg = preload("res://data/world/overworld_paths.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const DebugScript = preload("res://scripts/world/debug/overworld_debug.gd")

const STRIDE := 7
const BIG := 1 << 20

var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var cell_vox := 4
var build_ms := 0.0
## Column plan, see the header.
var cols := PackedInt32Array()
var cell_mask := PackedByteArray()
## Vector2i(from_id, to_id) -> {h: PackedInt32Array floor height per path voxel, cells, lock: PackedByteArray (1 footprint, 2 bridge / outside), road: index}.
var profiles := {}
## One entry per voxelized road: {from_id, to_id, class, cells, steps, landings, gaps, max_rise, cols, cut, fill, ms}.
var edges: Array = []
var skipped := 0   # fallback roads (old corridor, not voxelized)

var _h := PackedInt32Array()
var _land := PackedByteArray()
var _water := PackedByteArray()
var _fp := PackedInt32Array()       # node id + 2 of the footprint the cell is in, 0 = none
var _tun := {}                      # column key -> 1: tunnel column (step 5c-2)
var _cols := {}                     # column key (vx * size_z + vz) -> Vector4i(floor_h, material, terrain_h, road index)
var _landings := 0


## `t` = OverworldTerrain.Terrain after OverworldFlatten, `paths` = OverworldPaths result (step 5a), `layout` = layout of the placed sites.
static func build(t: Object, paths: RefCounted, layout: RefCounted) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load("res://scripts/world/overworld_pathvox.gd") as GDScript).new()
	r._run(t, paths, layout)
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r


# --- public read API ------------------------------------------------------------------------------------------------------

func has_road(from_id: int, to_id: int) -> bool:
	return profiles.has(Vector2i(from_id, to_id))


@warning_ignore("integer_division")
func column_count() -> int:
	return cols.size() / STRIDE


## Columns flagged as tunnel (step 5c-2).
func tunnel_count() -> int:
	var n := 0
	for k in range(6, cols.size(), STRIDE):
		n += cols[k]
	return n


## Floor height (voxels above the plane) of the path at the centre of cell i of road from -> to; -1 when the road is not voxelized.
@warning_ignore("integer_division")
func cell_height(from_id: int, to_id: int, i: int) -> int:
	var pr: Variant = profiles.get(Vector2i(from_id, to_id))
	if pr == null:
		return -1
	var h: PackedInt32Array = (pr as Dictionary)["h"]
	return h[clampi(i * cell_vox + cell_vox / 2, 0, h.size() - 1)]


## World points the token walks along the road from -> to, door cell to door cell, one per path voxel where the height or the direction
## changes (every voxel of a stair). Y is the floor height; bridge cells ask `bridge_y` (Callable(Vector2 cell) -> float: the bridge deck level).
## Empty when the road is not voxelized. The caller adds its own lift.
func token_points(from_id: int, to_id: int, bridge_y: Callable) -> PackedVector3Array:
	var out := PackedVector3Array()
	var pr: Variant = profiles.get(Vector2i(from_id, to_id))
	if pr == null:
		return out
	var rec: Dictionary = pr
	var h: PackedInt32Array = rec["h"]
	var lock: PackedByteArray = rec["lock"]
	var cells: Array[Vector2i] = rec["cells"]
	var n := cells.size()
	var vs := OverworldVoxel.VOXEL_SIZE
	var samples: Array[Vector3] = []
	for i in n:
		var c := cells[i]
		var din := (c - cells[i - 1]) if i > 0 else (cells[1] - c)
		var dout := (cells[i + 1] - c) if i < n - 1 else din
		for j in cell_vox:
			var k := i * cell_vox + j
			var a := (float(j) + 0.5 - float(cell_vox) * 0.5) * vs
			var d := din if a < 0.0 else dout
			var y := float(h[k]) * vs
			if lock[k] == 2 and bridge_y.is_valid():
				y = float(bridge_y.call(Vector2(c)))
			samples.append(Vector3(float(c.x) + float(d.x) * a, y, float(c.y) + float(d.y) * a))
	var m := samples.size()
	for s in m:
		if s == 0 or s == m - 1:
			out.append(samples[s])
			continue
		var prev := samples[s] - samples[s - 1]
		var next := samples[s + 1] - samples[s]
		if not is_equal_approx(samples[s].y, samples[s - 1].y) or not is_equal_approx(samples[s].y, samples[s + 1].y) \
				or prev.cross(next).length_squared() > 0.000001:
			out.append(samples[s])
	return out


## Flat top-face ribbon over the columns of road from -> to (surface 0, no material set), lifted Cfg.RIBBON_LIFT above them.
## Runs of columns of equal height along z are merged into one quad. Empty mesh when the road is not voxelized.
func ribbon_mesh(from_id: int, to_id: int) -> ArrayMesh:
	var pr: Variant = profiles.get(Vector2i(from_id, to_id))
	if pr == null:
		return ArrayMesh.new()
	var ri: int = (pr as Dictionary)["road"]
	var vs := OverworldVoxel.VOXEL_SIZE
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any := false
	var n := column_count()
	var i := 0
	while i < n:
		var b := i * STRIDE
		if cols[b + 5] != ri:
			i += 1
			continue
		var j := i
		while j + 1 < n:
			var p := j * STRIDE
			var q := (j + 1) * STRIDE
			if cols[q] == cols[b] and cols[q + 1] == cols[p + 1] + 1 and cols[q + 2] == cols[b + 2] and cols[q + 5] == ri:
				j += 1
			else:
				break
		var e := j * STRIDE
		var xa := float(x0) - 0.5 + float(cols[b]) * vs
		var xb := xa + vs
		var za := float(z0) - 0.5 + float(cols[b + 1]) * vs
		var zb := float(z0) - 0.5 + float(cols[e + 1] + 1) * vs
		var y := float(cols[b + 2]) * vs + Cfg.RIBBON_LIFT
		var va := Vector3(xa, y, za)
		var vb := Vector3(xb, y, za)
		var vc := Vector3(xb, y, zb)
		var vd := Vector3(xa, y, zb)
		for v in [va, vb, vc, va, vc, vd]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
		any = true
		i = j + 1
	return st.commit() if any else ArrayMesh.new()


func content_hash() -> String:
	var keys: Array = profiles.keys()
	keys.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	var flat: Array = [cols, cell_mask]
	for k: Vector2i in keys:
		flat.append([k, (profiles[k] as Dictionary)["h"]])
	return DebugScript.hash_variant(flat)


## One line per voxelized road + a total line.
func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var steps := 0
	var lands := 0
	var gaps := 0
	for e in edges:
		steps += int(e["steps"])
		lands += int(e["landings"])
		gaps += int(e["gaps"])
		out.append("pathvox %d -> %d %s: %d cells, %d columns (%d cut, %d fill), %d stair steps, max rise %d, %d landings, %d gaps, %d tunnel columns, %.2f ms" % [
				e["from_id"], e["to_id"], PathsScript.CLASS_NAMES[int(e["class"])], e["cells"], e["cols"], e["cut"], e["fill"], e["steps"],
				e["max_rise"], e["landings"], e["gaps"], e["tunnels"], e["ms"]])
	out.append("pathvox: %d roads, %d skipped (fallback), %d columns (%d tunnel), %d stair steps, %d landings, %d gaps, %.1f ms" % [
			edges.size(), skipped, column_count(), tunnel_count(), steps, lands, gaps, build_ms])
	return out


## Rule violations. Empty = all rules hold. Rules: every routed road has a profile; 1 voxel per step (no jump between neighbouring path
## voxels except across bridges / footprints); every dry path cell is painted (by its own road or an earlier one); floors inside the world.
func check(paths: RefCounted) -> Array[String]:
	var bad: Array[String] = []
	var sz := nz * cell_vox
	for ri in paths.roads.size():
		var road: Dictionary = paths.roads[ri]
		if bool(road["fallback"]):
			continue
		var key := Vector2i(int(road["from_id"]), int(road["to_id"]))
		var tag := "%d -> %d: " % [key.x, key.y]
		if not profiles.has(key):
			bad.append(tag + "no voxel profile")
			continue
		var rec: Dictionary = profiles[key]
		var h: PackedInt32Array = rec["h"]
		var lock: PackedByteArray = rec["lock"]
		for k in range(0, h.size() - 1):
			if lock[k] != 0 or lock[k + 1] != 0:
				continue
			var d := absi(h[k + 1] - h[k])
			if d > 1:
				bad.append(tag + "stair step of %d voxels at path voxel %d" % [d, k])
		var cells: Array[Vector2i] = rec["cells"]
		for i in cells.size():
			if lock[i * cell_vox] != 0:
				continue
			var ix := cells[i].x - x0
			var iz := cells[i].y - z0
			var missing := 0
			for dz in cell_vox:
				for dx in cell_vox:
					if not _cols.has((ix * cell_vox + dx) * sz + iz * cell_vox + dz):
						missing += 1
			if missing > 0:
				bad.append(tag + "cell (%d,%d): %d of %d columns not painted" % [cells[i].x, cells[i].y, missing, cell_vox * cell_vox])
	for k in range(0, cols.size(), STRIDE):
		if cols[k + 2] < 1 or cols[k + 2] > OverworldVoxel.MAX_HEIGHT - 8:
			bad.append("column (%d,%d): floor height %d outside the world" % [cols[k], cols[k + 1], cols[k + 2]])
		if cols[k + 6] == 1 and cols[k + 4] - cols[k + 2] < Cfg.TUNNEL_HEAD + Cfg.TUNNEL_ROOF:
			bad.append("column (%d,%d): tunnel with only %d voxels of ground over the floor" % [cols[k], cols[k + 1], cols[k + 4] - cols[k + 2]])
	return bad


# --- build ----------------------------------------------------------------------------------------------------------------

@warning_ignore("integer_division")
func _run(t: Object, paths: RefCounted, layout: RefCounted) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	cell_vox = roundi(1.0 / OverworldVoxel.VOXEL_SIZE)
	_h = t.heights_vox
	_land = t.land
	_water = t.water
	var total := nx * nz
	cell_mask.resize(total)
	cell_mask.fill(0)
	_fp.resize(total)
	_fp.fill(0)
	var rooms: Dictionary = layout.rooms
	var ids: Array = rooms.keys()
	ids.sort()
	for id in ids:
		var id_i: int = id
		var r: Rect2i = rooms[id_i]
		for z in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				var ix := x - x0
				var iz := z - z0
				if ix >= 0 and iz >= 0 and ix < nx and iz < nz:
					_fp[iz * nx + ix] = id_i + 2
	if _h.size() != total:
		push_warning("OverworldPathVox: terrain has no exact heights, nothing voxelized")
		return
	for ri in paths.roads.size():
		var road: Dictionary = paths.roads[ri]
		if bool(road["fallback"]):
			skipped += 1
			continue
		_voxelize(road, ri)
	var keys: Array = _cols.keys()
	keys.sort()
	var sz := nz * cell_vox
	cols.resize(keys.size() * STRIDE)
	var w := 0
	for key: int in keys:
		var v: Vector4i = _cols[key]
		cols[w] = key / sz
		cols[w + 1] = key % sz
		cols[w + 2] = v.x
		cols[w + 3] = v.y
		cols[w + 4] = v.z
		cols[w + 5] = v.w
		cols[w + 6] = int(_tun.get(key, 0))
		w += STRIDE


func _idx(c: Vector2i) -> int:
	var ix := c.x - x0
	var iz := c.y - z0
	if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
		return -1
	return iz * nx + ix


@warning_ignore("integer_division")
func _voxelize(road: Dictionary, ri: int) -> void:
	var t0 := Time.get_ticks_usec()
	var cells: Array[Vector2i] = road["cells"]
	var kinds: PackedByteArray = road["kinds"]
	var n := cells.size()
	if n < 3:
		return
	var cls: int = road["class"]
	var mat := OverworldVoxel.ROAD if cls == PathsScript.CLASS_ROAD else OverworldVoxel.TRAIL
	var width: int = Cfg.ROAD_WIDTH_VOX if cls == PathsScript.CLASS_ROAD else Cfg.TRAIL_WIDTH_VOX
	width = maxi(width - width % 2, 2)
	var cv := cell_vox
	var total := n * cv
	var sz := nz * cv
	# Terrain height T and lock per path voxel. lock 1 = footprint (platform height, never touched), 2 = bridge / outside (no constraint).
	var t_h := PackedInt32Array()
	t_h.resize(total)
	var lock := PackedByteArray()
	lock.resize(total)
	var cell_ci := PackedInt32Array()
	cell_ci.resize(n)
	for i in n:
		var ci := _idx(cells[i])
		cell_ci[i] = ci
		var th := BIG
		var lk := 0
		if ci < 0:
			lk = 2
		elif _fp[ci] != 0:
			lk = 1
			th = _h[ci]
		elif kinds[i] == PathsScript.KIND_BRIDGE or _water[ci] == 1 or _land[ci] == 0:
			lk = 2
		else:
			th = _h[ci]
		for j in cv:
			t_h[i * cv + j] = th
			lock[i * cv + j] = lk
	var h := _envelope(t_h)
	# Footprint voxels keep the platform height (lock 1 = never touched): the envelope must not pull them down towards a lower approach,
	# or the approach cone _anchor_ends raises from the platform meets a lowered footprint edge with a jump (steep token step).
	for k in total:
		if lock[k] == 1:
			h[k] = t_h[k]
	_anchor_ends(h, t_h, lock)
	_landings = 0
	_insert_all_landings(h, lock)
	# Reach of every LONG step (step 5c-2): path voxels around the cell boundary where the stair of the step is.
	var reach := PackedByteArray()
	reach.resize(total)
	var rises: PackedInt32Array = road["rises"]
	for i in range(1, n):
		if kinds[i] != PathsScript.KIND_LONG:
			continue
		var rise := absi(rises[i])
		var rr := rise + ((rise - 1) / Cfg.LANDING_EVERY) * Cfg.LANDING_LEN + Cfg.TUNNEL_REACH_EXTRA
		for k in range(maxi(i * cv - rr, 0), mini(i * cv + rr, total)):
			if lock[k] == 0:
				reach[k] = 1
	# Columns: a width x width square around the centre of every dry path cell, each column on the nearest path cell.
	var lo := (cv - width) / 2
	var best := {}   # column key -> Vector3i(chebyshev distance in half voxels, cell index, path voxel index)
	for i in n:
		var ci := cell_ci[i]
		if ci < 0 or lock[i * cv] != 0:
			continue
		var c := cells[i]
		var din := (c - cells[i - 1]) if i > 0 else (cells[1] - c)
		var dout := (cells[i + 1] - c) if i < n - 1 else din
		var ix := c.x - x0
		var iz := c.y - z0
		var own_t := t_h[i * cv]
		cell_mask[ci] = 1
		for lz in range(lo, lo + width):
			for lx in range(lo, lo + width):
				var vx := ix * cv + lx
				var vz := iz * cv + lz
				if vx < 0 or vz < 0 or vx >= nx * cv or vz >= sz:
					continue
				var j := (vz / cv) * nx + (vx / cv)
				if j != ci and (_land[j] == 0 or _water[j] == 1 or _fp[j] != 0 or _h[j] != own_t):
					continue
				var ou := 2 * lx + 1 - cv
				var ov := 2 * lz + 1 - cv
				var cheb := maxi(absi(ou), absi(ov))
				var key := vx * sz + vz
				if best.has(key):
					var cur: Vector3i = best[key]
					if cur.x <= cheb:
						continue
				# Position along the path in half voxels: before the cell centre along the way in, after it along the way out.
				var pin := ou * din.x + ov * din.y
				var pout := ou * dout.x + ov * dout.y
				var s2 := 2 * cv * i + cv + mini(pin, 0) + maxi(pout, 0)
				best[key] = Vector3i(cheb, i, clampi(floori(float(s2) / 2.0), 0, total - 1))
	var added := 0
	var cut := 0
	var fill := 0
	var tunnels := 0
	for key: int in best:
		if _cols.has(key):
			continue
		var v: Vector3i = best[key]
		var vx := key / sz
		var vz := key % sz
		var terrain_h := _h[(vz / cv) * nx + (vx / cv)]
		var floor_h := h[v.z]
		if floor_h < terrain_h:
			cut += 1
		elif floor_h > terrain_h:
			fill += 1
		_cols[key] = Vector4i(floor_h, mat, terrain_h, ri)
		if reach[v.z] == 1 and terrain_h - floor_h >= Cfg.TUNNEL_HEAD + Cfg.TUNNEL_ROOF:
			_tun[key] = 1
			tunnels += 1
		added += 1
	profiles[Vector2i(int(road["from_id"]), int(road["to_id"]))] = {"h": h, "cells": cells, "lock": lock, "road": ri}
	var steps := 0
	var gaps := 0
	var max_rise := 0
	for k in range(0, total - 1):
		if lock[k] != 0 or lock[k + 1] != 0:
			continue
		var d := absi(h[k + 1] - h[k])
		if d == 1:
			steps += 1
		elif d > 1:
			gaps += 1
	for i in range(1, n):
		max_rise = maxi(max_rise, absi(int(road["rises"][i])))
	edges.append({"from_id": road["from_id"], "to_id": road["to_id"], "class": cls, "cells": n, "steps": steps, "landings": _landings,
			"gaps": gaps, "max_rise": max_rise, "cols": added, "cut": cut, "fill": fill, "tunnels": tunnels, "ms": (Time.get_ticks_usec() - t0) / 1000.0})


## Highest profile H <= T with |H[k+1] - H[k]| <= 1: H[k] = min over j of T[j] + |k - j| (two passes).
func _envelope(t_h: PackedInt32Array) -> PackedInt32Array:
	var f := t_h.duplicate()
	var m := f.size()
	for k in range(1, m):
		f[k] = mini(f[k], f[k - 1] + 1)
	for k in range(m - 2, -1, -1):
		f[k] = mini(f[k], f[k + 1] + 1)
	return f


## Footprint ends: the profile must meet the platform height at the footprint edge. Where the envelope stays lower (the approach is below
## the platform) it is raised along a 1-voxel-per-step cone out of the platform edge: a stair built up in the approach columns, capped at
## Cfg.FILL_MAX over the terrain, except where that cap would drop more than 1 voxel from the voxel before (the cone stays continuous).
func _anchor_ends(h: PackedInt32Array, t_h: PackedInt32Array, lock: PackedByteArray) -> void:
	var m := h.size()
	var k := 0
	while k < m and lock[k] == 1:
		k += 1
	if k > 0 and k < m:
		var plat := t_h[k - 1]
		var d := 1
		var prev := plat
		for q in range(k, m):
			var a := plat - d
			if a <= h[q] or lock[q] != 0:
				break
			# Capped at FILL_MAX over the terrain, but never more than 1 under the voxel before (a terrain drop at a cell edge would leave a
			# jump the token climbs vertically): there the fill goes higher.
			h[q] = maxi(mini(a, t_h[q] + Cfg.FILL_MAX), prev - 1)
			prev = h[q]
			d += 1
	var e := m - 1
	while e >= 0 and lock[e] == 1:
		e -= 1
	if e < m - 1 and e >= 0:
		var plat2 := t_h[e + 1]
		var d2 := 1
		var prev2 := plat2
		for q in range(e, -1, -1):
			var a2 := plat2 - d2
			if a2 <= h[q] or lock[q] != 0:
				break
			h[q] = maxi(mini(a2, t_h[q] + Cfg.FILL_MAX), prev2 - 1)
			prev2 = h[q]
			d2 += 1


## Left to right over the profile: every climb of more than LANDING_EVERY unit steps gets landings (see _insert_landings).
func _insert_all_landings(h: PackedInt32Array, lock: PackedByteArray) -> void:
	var m := h.size()
	var k := 0
	while k < m - 1:
		var s := h[k + 1] - h[k]
		if absi(s) != 1:
			k += 1
			continue
		var b := k
		while b + 1 < m and h[b + 1] - h[b] == s:
			b += 1
		if b - k > Cfg.LANDING_EVERY:
			b = _insert_landings(h, lock, k, b, s)
		k = b


## The run a..b (unit steps of sign s along the path) is rewritten from its lower end outwards: a LANDING_LEN flat after every LANDING_EVERY
## steps, as many as the flat upper plateau beyond the upper end has room for (never into a footprint or bridge voxel). The run grows
## into the plateau only. Returns the index where the scan continues.
@warning_ignore("integer_division")
func _insert_landings(h: PackedInt32Array, lock: PackedByteArray, a: int, b: int, s: int) -> int:
	var steps := b - a
	var up_dir := 1 if s > 0 else -1   # index direction from the lower end to the upper end
	var lo := a if s > 0 else b
	var hi := b if s > 0 else a
	var top := h[hi]
	var room := 0
	var q := hi + up_dir
	while q >= 0 and q < h.size() and h[q] == top and lock[q] == 0:
		room += 1
		q += up_dir
	var n_land := mini((steps - 1) / Cfg.LANDING_EVERY, room / Cfg.LANDING_LEN)
	if n_land <= 0:
		return b
	var v := h[lo]
	var idx := 0
	var used := 0
	for st in range(1, steps + 1):
		v += 1
		idx += 1
		h[lo + up_dir * idx] = v
		if st % Cfg.LANDING_EVERY == 0 and st < steps and used < n_land:
			for l in Cfg.LANDING_LEN:
				idx += 1
				h[lo + up_dir * idx] = v
			used += 1
	_landings += used
	return (lo + up_dir * idx) if s > 0 else b
