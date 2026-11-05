class_name OverworldWater
extends RefCounted
## Step 2c: rivers, ponds and surface materials, run by OverworldIsland.build() after the mesas. Pure logic, no nodes.
## Sees only the island arrays, never rooms, nodes or paths. Noise / rng seed = island seed ^ WaterStyle.WATER_SALT.
## Tunables: data/world/overworld_water.gd.
##
## Rivers (1-2): a river starts at the foot of a mesa (the cell 2-3 cells out, on the highest ground, nearest to the
## middle of the gap between that mesa and its neighbour), runs through the valley between the two mesas and ends on a rim
## cell. The route is a 4-way A* on the island's own heights: a plain step costs 10, smooth noise adds a little so the
## river bends, cells far from any mesa cost more (it hugs the valley), rim cells cost more (it does not skim the coast),
## a rise costs per voxel (a gorge through a hill, only when nothing else reaches the sea), mesa cells and cells next to a
## mesa are blocked. The target is the rim cell nearest to where the valley ray (perpendicular to the line between the two
## mesa centres, through its middle) leaves the island, so the river crosses the island.
## Channel: the water surface is the bank height minus a depth that steps 1 -> 2 -> 3 voxels along the river and never
## rises (it can only stay or drop), the width steps 1 -> 2 -> 3 cells. Carving lowers heights_vox of every water cell to
## its surface, so water always sits below its banks (the lowland is the lowest ground, 4 voxels, the surface is at most
## 3 below it, never under 1).
## Ponds (1-3): small noisy ellipses on flat ground (every cell one height, every neighbour at least as high), clear of
## rivers, mesas and the coast; surface 1-2 voxels below the bank.
## Surface materials (isl.surface_mat, OverworldVoxel ids): WATER on water; STONE (grey) on cliff-foot patches (the lower
## side of a height step >= CLIFF_DROP, clumped by noise, plus a one cell scree ring) and on clumps in RUINED_HILL ground
## away from cliff edges; GRASS (mint) everywhere else. Cliff faces are peach clay: OverworldVoxelTerrain writes a CLAY
## run into every column that has a lower neighbour (the faces are read from isl.heights_vox).
## Outputs on the island: water (1 = water), water_kind (0 none, 1 river, 2 pond), surface_mat, rivers, ponds.

const Style = preload("res://data/world/overworld_style.gd")
const W = preload("res://data/world/overworld_water.gd")

const KEY_BITS := 20
const KEY_MASK := (1 << 20) - 1
const FAR := 999

var _isl: OverworldIsland
var _nx := 0
var _nz := 0
var _total := 0
var _rng := RandomNumberGenerator.new()
var _seed := 0
var _h0 := PackedInt32Array()          # heights before carving
var _coast := PackedInt32Array()       # 4-way distance to the sea, 1 on the rim
var _dmesa := PackedInt32Array()       # 4-way distance to the nearest mesa cell, FAR when there is none
var _nmesa := PackedByteArray()        # number of the nearest mesa (1..), 0 when none
var _wdist := PackedInt32Array()       # 4-way distance to the nearest water cell, FAR when there is none
var _have_water := false
var _water := PackedByteArray()
var _kind := PackedByteArray()
var _owner := PackedByteArray()        # river number (1..) of a river cell
var _surface := PackedByteArray()
var _mcost := PackedInt32Array()       # meander cost per cell
var _rim := PackedInt32Array()         # rim cells a river may end on
var _heap := PackedInt64Array()
var _scratch := PackedByteArray()
var _mouths: Array[int] = []


static func apply(isl: OverworldIsland, base_seed: int) -> void:
	var w := OverworldWater.new()
	w._run(isl, base_seed)


func _run(isl: OverworldIsland, base_seed: int) -> void:
	_isl = isl
	_nx = isl.nx
	_nz = isl.nz
	_total = _nx * _nz
	assert(_total < (1 << KEY_BITS), "OverworldWater: grid too big for the heap key")
	_seed = base_seed ^ W.WATER_SALT
	_rng.seed = _seed
	_h0 = isl.heights_vox.duplicate()
	var t := Time.get_ticks_usec()
	_prepare()
	t = isl._lap("water_prep", t)
	_make_rivers()
	t = isl._lap("rivers", t)
	_make_ponds()
	t = isl._lap("ponds", t)
	_make_surface()
	isl._lap("surface", t)
	isl.water = _water
	isl.water_kind = _kind
	isl.surface_mat = _surface


# --- preparation -----------------------------------------------------------------------------------

func _prepare() -> void:
	var sea := PackedByteArray()
	sea.resize(_total)
	for i in _total:
		sea[i] = 1 if _isl.land[i] == 0 else 0
	_coast = _bfs(sea)["dist"]
	var mres := _bfs(_isl.mesa_ids)
	_dmesa = mres["dist"]
	_nmesa = mres["ids"]
	for i in _total:
		if _dmesa[i] < 0:
			_dmesa[i] = FAR
	_water.resize(_total)
	_water.fill(0)
	_kind.resize(_total)
	_kind.fill(0)
	_owner.resize(_total)
	_owner.fill(0)
	_scratch.resize(_total)
	_scratch.fill(0)
	_wdist.resize(_total)
	_wdist.fill(FAR)
	_have_water = false
	var meander := _noise(_seed + 21, W.MEANDER_FREQ, 2)
	_mcost.resize(_total)
	_rim.clear()
	for iz in _nz:
		for ix in _nx:
			var i := iz * _nx + ix
			_mcost[i] = int((meander.get_noise_2d(ix, iz) * 0.5 + 0.5) * float(W.MEANDER_AMP))
			if _isl.land[i] == 1 and _coast[i] == 1 and _isl.mesa_ids[i] == 0 and _dmesa[i] >= W.MESA_CLEAR:
				_rim.append(i)
	_isl.rivers.clear()
	_isl.ponds.clear()


## {dist: PackedInt32Array, ids: PackedByteArray}. 4-way distance to the nearest cell with src[i] != 0 (0 on those cells,
## -1 when none is reachable) and that cell's src value. Walks the whole grid, sea included.
func _bfs(src: PackedByteArray) -> Dictionary:
	var dist := PackedInt32Array()
	dist.resize(_total)
	dist.fill(-1)
	var ids := PackedByteArray()
	ids.resize(_total)
	var queue := PackedInt32Array()
	for i in _total:
		if src[i] != 0:
			dist[i] = 0
			ids[i] = src[i]
			queue.append(i)
	var head := 0
	while head < queue.size():
		var i := queue[head]
		head += 1
		for j in _nb4(i):
			if dist[j] == -1:
				dist[j] = dist[i] + 1
				ids[j] = ids[i]
				queue.append(j)
	return {"dist": dist, "ids": ids}


@warning_ignore("integer_division")
func _nb4(i: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var ix := i % _nx
	var iz := i / _nx
	if ix > 0:
		out.append(i - 1)
	if ix < _nx - 1:
		out.append(i + 1)
	if iz > 0:
		out.append(i - _nx)
	if iz < _nz - 1:
		out.append(i + _nx)
	return out


@warning_ignore("integer_division")
func _cell(i: int) -> Vector2i:
	return Vector2i(i % _nx, i / _nx)


static func _noise(noise_seed: int, freq: float, octaves: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = noise_seed
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_type = FastNoiseLite.FRACTAL_FBM if octaves > 1 else FastNoiseLite.FRACTAL_NONE
	n.fractal_octaves = octaves
	return n


func _refresh_wdist() -> void:
	_wdist = _bfs(_water)["dist"]
	for i in _total:
		if _wdist[i] < 0:
			_wdist[i] = FAR
	_have_water = true


# --- rivers ----------------------------------------------------------------------------------------

## [{a, b}] mesa indices (0-based; b = -1: no second mesa, the island centre stands in). First the pair of mesas closest to
## each other, then the next pair; with only one pair the second river starts under the other mesa.
func _river_specs() -> Array[Dictionary]:
	var specs: Array[Dictionary] = []
	var n := _isl.mesa_info.size()
	if n == 0:
		return specs
	if n == 1:
		specs.append({"a": 0, "b": -1})
		return specs
	var pairs: Array = []
	for a in n:
		for b in range(a + 1, n):
			var ca := Vector2(_isl.mesa_info[a]["centre"])
			var cb := Vector2(_isl.mesa_info[b]["centre"])
			pairs.append([ca.distance_to(cb), a, b])
	pairs.sort_custom(func(p: Array, q: Array) -> bool:
		if p[0] != q[0]:
			return p[0] < q[0]
		if p[1] != q[1]:
			return p[1] < q[1]
		return p[2] < q[2])
	specs.append({"a": pairs[0][1], "b": pairs[0][2]})
	if pairs.size() > 1:
		specs.append({"a": pairs[1][1], "b": pairs[1][2]})
	specs.append({"a": pairs[0][2], "b": pairs[0][1]})
	return specs


func _make_rivers() -> void:
	var want := _rng.randi_range(W.RIVERS_MIN, W.RIVERS_MAX)
	var made := 0
	for spec in _river_specs():
		if made >= want:
			break
		var route := _route_river(int(spec["a"]), int(spec["b"]))
		if route.is_empty():
			continue
		_carve_river(route, made)
		made += 1


## {path, source, mouth} or {}.
@warning_ignore("integer_division")
func _route_river(a: int, b: int) -> Dictionary:
	var ca := Vector2(_isl.mesa_info[a]["centre"])
	var cb := Vector2(_isl.box.get_center())
	if b >= 0:
		cb = Vector2(_isl.mesa_info[b]["centre"])
	var mid := (ca + cb) * 0.5
	var axis := cb - ca
	axis = axis.normalized() if axis.length() > 0.001 else Vector2.RIGHT
	var perp := Vector2(-axis.y, axis.x)
	var src := _pick_source(a + 1, mid)
	if src < 0:
		return {}
	# Valley rays: from the middle of the gap, both ways along the perpendicular, to where they leave the land.
	var rays: Array = []
	for side in [1, -1]:
		var dir := perp * float(side)
		var end := mid
		var ray_len := 0.0
		var t := 0.0
		while t < float(maxi(_nx, _nz)):
			var p := mid + dir * t
			var ix := roundi(p.x)
			var iz := roundi(p.y)
			if ix < 0 or iz < 0 or ix >= _nx or iz >= _nz or _isl.land[iz * _nx + ix] == 0:
				break
			end = p
			ray_len = t
			t += 1.0
		rays.append([ray_len, side, end])
	rays.sort_custom(func(p: Array, q: Array) -> bool:
		if p[0] != q[0]:
			return p[0] > q[0]
		return p[1] > q[1])
	var tries := 0
	for ray in rays:
		var end: Vector2 = ray[2]
		var cand: Array = []
		for r in _rim:
			cand.append([(Vector2(r % _nx, r / _nx) - end).length_squared(), r])
		cand.sort_custom(func(p: Array, q: Array) -> bool:
			if p[0] != q[0]:
				return p[0] < q[0]
			return p[1] < q[1])
		var tried: Array[int] = []
		for c in cand:
			if tries >= W.MOUTH_TRIES:
				break
			var target: int = c[1]
			if _near_any(target, tried, W.MOUTH_SPACING) or _near_any(target, _mouths, W.MOUTH_GAP):
				continue
			tried.append(target)
			tries += 1
			var path := _astar(src, target)
			if path.size() >= W.RIVER_MIN_LEN:
				return {"path": path, "source": src, "mouth": target}
	return {}


func _near_any(cell: int, others: Array[int], dist: int) -> bool:
	var c := _cell(cell)
	for o in others:
		var d := _cell(o)
		if absi(c.x - d.x) + absi(c.y - d.y) < dist:
			return true
	return false


## Source: on the nearest-mesa ground 2-3 cells from mesa `mesa_id` (1-based), highest ground first, then closest to `mid`.
@warning_ignore("integer_division")
func _pick_source(mesa_id: int, mid: Vector2) -> int:
	for pass_i in 2:
		var dmax: int = W.SOURCE_DIST_MAX if pass_i == 0 else W.SOURCE_DIST_RELAX
		var best := -1
		var best_s := -1.0e20
		for i in _total:
			if _isl.land[i] == 0 or _isl.mesa_ids[i] != 0 or _water[i] == 1 or _nmesa[i] != mesa_id:
				continue
			var dm := _dmesa[i]
			if dm < W.SOURCE_DIST_MIN or dm > dmax or _coast[i] < W.SOURCE_COAST_MIN:
				continue
			if _have_water and _wdist[i] <= W.RIVER_GAP + 2:
				continue
			var s := float(_h0[i]) * 2.0 - Vector2(i % _nx, i / _nx).distance_to(mid)
			if s > best_s:
				best = i
				best_s = s
		if best >= 0:
			return best
	return -1


func _passable(j: int) -> bool:
	if _isl.land[j] == 0 or _isl.mesa_ids[j] != 0 or _water[j] == 1:
		return false
	if _dmesa[j] < W.MESA_CLEAR:
		return false
	if _have_water and _wdist[j] <= W.RIVER_GAP:
		return false
	return true


func _step_cost(i: int, j: int) -> int:
	var c: int = W.STEP_COST + _mcost[j]
	var dm := _dmesa[j]
	if dm > W.OFF_VALLEY_FROM:
		c += mini(dm - W.OFF_VALLEY_FROM, W.OFF_VALLEY_CAP) * W.OFF_VALLEY_COST
	var dh := _h0[j] - _h0[i]
	if dh > 0:
		c += dh * W.UPHILL_COST
	if _coast[j] == 1:
		c += W.RIM_COST
	return c


func _heur(i: int, dst: int) -> int:
	var a := _cell(i)
	var b := _cell(dst)
	return (absi(a.x - b.x) + absi(a.y - b.y)) * W.STEP_COST


## Cell indices source -> target, or empty when the target cannot be reached.
func _astar(src: int, dst: int) -> PackedInt32Array:
	var g := PackedInt32Array()
	g.resize(_total)
	g.fill(-1)
	var came := PackedInt32Array()
	came.resize(_total)
	came.fill(-1)
	var closed := PackedByteArray()
	closed.resize(_total)
	_heap.clear()
	g[src] = 0
	_heap_push((_heur(src, dst) << KEY_BITS) | src)
	var found := false
	while not _heap.is_empty():
		var i := _heap_pop() & KEY_MASK
		if closed[i] == 1:
			continue
		closed[i] = 1
		if i == dst:
			found = true
			break
		for j in _nb4(i):
			if closed[j] == 1 or not _passable(j):
				continue
			var c := g[i] + _step_cost(i, j)
			if g[j] == -1 or c < g[j]:
				g[j] = c
				came[j] = i
				_heap_push(((c + _heur(j, dst)) << KEY_BITS) | j)
	var out := PackedInt32Array()
	if not found:
		return out
	var k := dst
	while k != -1:
		out.append(k)
		k = came[k]
	out.reverse()
	return out


func _heap_push(key: int) -> void:
	_heap.append(key)
	var c := _heap.size() - 1
	while c > 0:
		var p := (c - 1) >> 1
		if _heap[p] <= _heap[c]:
			break
		var tmp := _heap[p]
		_heap[p] = _heap[c]
		_heap[c] = tmp
		c = p


func _heap_pop() -> int:
	var top := _heap[0]
	var last := _heap[_heap.size() - 1]
	_heap.resize(_heap.size() - 1)
	var n := _heap.size()
	if n > 0:
		_heap[0] = last
		var p := 0
		while true:
			var l := p * 2 + 1
			if l >= n:
				break
			var c := l
			if l + 1 < n and _heap[l + 1] < _heap[l]:
				c = l + 1
			if _heap[p] <= _heap[c]:
				break
			var tmp := _heap[p]
			_heap[p] = _heap[c]
			_heap[c] = tmp
			p = c
	return top


## Carves the route into isl.heights_vox / _water. Surface never rises along the river; width cells join only when the
## bank beside them is 1..DEPTH_MAX voxels above that surface (so water always sits below its banks).
func _carve_river(route: Dictionary, index: int) -> void:
	var path: PackedInt32Array = route["path"]
	var n := path.size()
	var d2 := _rng.randf_range(W.DEPTH2_FROM_MIN, W.DEPTH2_FROM_MAX)
	var d3 := _rng.randf_range(W.DEPTH3_FROM_MIN, W.DEPTH3_FROM_MAX)
	var w2 := _rng.randf_range(W.WIDTH2_FROM_MIN, W.WIDTH2_FROM_MAX)
	var w3 := _rng.randf_range(W.WIDTH3_FROM_MIN, W.WIDTH3_FROM_MAX)
	var surf := 1 << 20
	var surfaces := PackedInt32Array()
	var max_width := 1
	for k in n:
		var i := path[k]
		var t := float(k) / float(maxi(n - 1, 1))
		var depth := 1
		if t >= d3:
			depth = W.DEPTH_MAX
		elif t >= d2:
			depth = 2
		var width := 1
		if t >= w3:
			width = 3
		elif t >= w2:
			width = 2
		max_width = maxi(max_width, width)
		surf = maxi(mini(surf, _h0[i] - depth), 1)
		surfaces.append(surf)
		var dirs: Array[Vector2i] = []
		if k > 0:
			dirs.append(_cell(i) - _cell(path[k - 1]))
		if k < n - 1:
			var o := _cell(path[k + 1]) - _cell(i)
			if dirs.is_empty() or dirs[0] != o:
				dirs.append(o)
		for d in dirs:
			for j in _footprint(i, d, width):
				_set_river_cell(j, i, surf, index + 1)
	var mouth: int = route["mouth"]
	_mouths.append(mouth)
	var count := 0
	for i in _total:
		if _owner[i] == index + 1:
			count += 1
	_isl.rivers.append({
		"index": index,
		"path": path,
		"surface": surfaces,
		"source": route["source"],
		"mouth": mouth,
		"reaches_rim": _coast[mouth] == 1,
		"cells": count,
		"max_width": max_width,
		"end_surface": surf,
	})
	_refresh_wdist()


func _footprint(i: int, d: Vector2i, width: int) -> Array[int]:
	var c := _cell(i)
	var p := Vector2i(d.y, d.x)
	var offs: Array[Vector2i] = [Vector2i.ZERO]
	if width == 2:
		offs = [Vector2i.ZERO, p]
	elif width >= 3:
		offs = [-p, Vector2i.ZERO, p]
	var out: Array[int] = []
	for o in offs:
		var x := c.x + o.x
		var z := c.y + o.y
		if x >= 0 and z >= 0 and x < _nx and z < _nz:
			out.append(z * _nx + x)
	return out


func _set_river_cell(j: int, centre: int, surf: int, owner_id: int) -> void:
	if j != centre:
		if _isl.land[j] == 0 or _isl.mesa_ids[j] != 0 or _dmesa[j] < W.MESA_CLEAR:
			return
		if _water[j] == 1 and _owner[j] != owner_id:
			return
		var dh := _h0[j] - surf
		if dh < 1 or dh > W.DEPTH_MAX:
			return
	if _water[j] == 1 and _owner[j] == owner_id:
		_isl.heights_vox[j] = mini(_isl.heights_vox[j], surf)
	else:
		_isl.heights_vox[j] = surf
	_water[j] = 1
	_kind[j] = 1
	_owner[j] = owner_id


# --- ponds -----------------------------------------------------------------------------------------

func _make_ponds() -> void:
	var want := _rng.randi_range(W.PONDS_MIN, W.PONDS_MAX)
	var noise := _noise(_seed + 31, W.POND_NOISE_FREQ, 1)
	var cands: Array[Dictionary] = []
	for _t in W.POND_TRIES:
		var c := _rng.randi_range(0, _total - 1)
		var rx := _rng.randf_range(W.POND_R_MIN, W.POND_R_MAX)
		var rz := _rng.randf_range(W.POND_R_MIN, W.POND_R_MAX)
		var depth := _rng.randi_range(W.POND_DEPTH_MIN, W.POND_DEPTH_MAX)
		var jitter := _rng.randf()
		if _isl.land[c] == 0 or _isl.mesa_ids[c] != 0 or _water[c] == 1:
			continue
		var shape := _pond_shape(c, rx, rz, noise)
		if not _pond_ok(shape):
			continue
		var score := jitter * 3.0 + minf(float(_coast[c]), 20.0) * 0.1
		var kind: int = _isl.region_kinds[c]
		if kind == Style.REGION_VILLAGE_BASIN or kind == Style.REGION_RIVER_VALLEY:
			score += W.POND_BASIN_BONUS
		cands.append({"idx": c, "score": score, "shape": shape, "depth": depth})
	cands.sort_custom(func(p: Dictionary, q: Dictionary) -> bool:
		if p["score"] != q["score"]:
			return p["score"] > q["score"]
		return p["idx"] < q["idx"])
	var centres: Array[Vector2] = []
	for cand in cands:
		if centres.size() >= want:
			break
		var cc := Vector2(_cell(cand["idx"]))
		var far_enough := true
		for o in centres:
			if o.distance_to(cc) < W.POND_SPACING:
				far_enough = false
		if not far_enough:
			continue
		centres.append(cc)
		var shape: PackedInt32Array = cand["shape"]
		var surf: int = _h0[cand["idx"]] - int(cand["depth"])
		for s in shape:
			_isl.heights_vox[s] = surf
			_water[s] = 1
			_kind[s] = 2
		_isl.ponds.append({
			"index": _isl.ponds.size(),
			"centre": cand["idx"],
			"cells": shape,
			"surface": surf,
			"depth": cand["depth"],
			"region_kind": _isl.region_kinds[cand["idx"]],
		})
	if not _isl.ponds.is_empty():
		_refresh_wdist()


## Cells of the noisy ellipse around c that are connected to c (c first).
@warning_ignore("integer_division")
func _pond_shape(c: int, rx: float, rz: float, noise: FastNoiseLite) -> PackedInt32Array:
	var cc := _cell(c)
	var rad := int(ceil(maxf(rx, rz))) + 1
	var side := 2 * rad + 1
	var mark := PackedByteArray()
	mark.resize(side * side)
	for dz in range(-rad, rad + 1):
		for dx in range(-rad, rad + 1):
			var x := cc.x + dx
			var z := cc.y + dz
			if x < 0 or z < 0 or x >= _nx or z >= _nz:
				continue
			var q := (float(dx) / rx) * (float(dx) / rx) + (float(dz) / rz) * (float(dz) / rz) + W.POND_WOBBLE * noise.get_noise_2d(x, z)
			if q < 1.0:
				mark[(dz + rad) * side + dx + rad] = 1
	var out := PackedInt32Array()
	var centre_local := rad * side + rad
	if mark[centre_local] == 0:
		return out
	var queue := PackedInt32Array([centre_local])
	mark[centre_local] = 2
	var head := 0
	while head < queue.size():
		var q := queue[head]
		head += 1
		var lx := q % side
		var lz := q / side
		out.append((cc.y + lz - rad) * _nx + cc.x + lx - rad)
		for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nxl: int = lx + off.x
			var nzl: int = lz + off.y
			if nxl < 0 or nzl < 0 or nxl >= side or nzl >= side:
				continue
			var nq := nzl * side + nxl
			if mark[nq] == 1:
				mark[nq] = 2
				queue.append(nq)
	return out


## Flat ground only: one height under the whole pond, every neighbour at least as high, clear of water, mesas and coast.
@warning_ignore("integer_division")
func _pond_ok(shape: PackedInt32Array) -> bool:
	if shape.size() < W.POND_MIN_CELLS:
		return false
	var h := _h0[shape[0]]
	for s in shape:
		_scratch[s] = 1
	var ok := true
	for s in shape:
		if _isl.land[s] == 0 or _isl.mesa_ids[s] != 0 or _h0[s] != h or _water[s] == 1:
			ok = false
		elif _wdist[s] < W.POND_RIVER_CLEAR or _coast[s] < W.POND_COAST_MIN or _dmesa[s] < W.POND_MESA_CLEAR:
			ok = false
		else:
			var c := _cell(s)
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					if dx == 0 and dz == 0:
						continue
					var x := c.x + dx
					var z := c.y + dz
					if x < 0 or z < 0 or x >= _nx or z >= _nz:
						ok = false
						continue
					var n := z * _nx + x
					if _scratch[n] == 1:
						continue
					if _isl.land[n] == 0 or _isl.mesa_ids[n] != 0 or _water[n] == 1 or _h0[n] < h:
						ok = false
		if not ok:
			break
	for s in shape:
		_scratch[s] = 0
	return ok


# --- surface materials -----------------------------------------------------------------------------

func _make_surface() -> void:
	_surface.resize(_total)
	_surface.fill(0)
	var stone_noise := _noise(_seed + 41, W.STONE_FREQ, 2)
	var ruin_noise := _noise(_seed + 42, W.RUIN_FREQ, 2)
	# Cliffs are read from the heights before carving, so river banks do not turn into rock patches.
	var foot := PackedByteArray()
	var cliff := PackedByteArray()
	foot.resize(_total)
	cliff.resize(_total)
	for i in _total:
		if _isl.land[i] == 0:
			continue
		for j in _nb4(i):
			if _isl.land[j] == 0:
				continue
			var d := _h0[j] - _h0[i]
			if d >= W.CLIFF_DROP:
				foot[i] = 1
			if absi(d) >= W.CLIFF_DROP:
				cliff[i] = 1
	var foot_stone := PackedByteArray()
	foot_stone.resize(_total)
	for iz in _nz:
		for ix in _nx:
			var i := iz * _nx + ix
			if _isl.land[i] == 0:
				continue
			if _water[i] == 1:
				_surface[i] = OverworldVoxel.WATER
				continue
			var s: int = OverworldVoxel.GRASS
			if foot[i] == 1 and stone_noise.get_noise_2d(ix, iz) * 0.5 + 0.5 >= W.STONE_FOOT_FROM:
				s = OverworldVoxel.STONE
				foot_stone[i] = 1
			elif _isl.region_kinds[i] == Style.REGION_RUINED_HILL and cliff[i] == 0 \
					and ruin_noise.get_noise_2d(ix, iz) * 0.5 + 0.5 >= W.RUIN_STONE_FROM:
				s = OverworldVoxel.STONE
			_surface[i] = s
	# Scree: one ring round the stone foot cells, on the same ground level, thinned by the same noise.
	var add := PackedInt32Array()
	for iz in _nz:
		for ix in _nx:
			var i := iz * _nx + ix
			if _surface[i] != OverworldVoxel.GRASS:
				continue
			if stone_noise.get_noise_2d(ix, iz) * 0.5 + 0.5 < W.SCREE_FROM:
				continue
			for j in _nb4(i):
				if foot_stone[j] == 1 and _h0[j] == _h0[i]:
					add.append(i)
					break
	for i in add:
		_surface[i] = OverworldVoxel.STONE
