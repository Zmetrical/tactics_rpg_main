class_name OverworldMesas
extends RefCounted
## Step 2b: mesas + regions, run by OverworldIsland.build() on the finished island (mask + terraces). Pure logic, no nodes.
## Sees only the island arrays, never rooms, nodes or paths. Noise seeds = island seed ^ Style.MESA_SALT.
## Tunables: data/world/overworld_style.gd, MESA_* and REGION_*.
##
## Mesas: 2-4 (MESA_COUNT_*). The first sits near the east end (boss side), the others use farthest-point sampling over
## seeded candidates, so they spread out. Each is a warped ellipse (sized from the island box), clipped to land that is at
## least MESA_COAST_MARGIN cells from the sea, cleaned to one piece with no thin cells, and kept at least MESA_GAP cells
## from every other mesa (the gap is the river valley). Top = lowland + MESA_RISE_MIN..MAX voxels, one flat height, vertical
## faces. 0-MESA_LEDGE_MAX ledges per mesa: a 2 cell wide band along the rim over one arc, MESA_LEDGE_DROP_MIN..MAX lower.
##
## Lowland = terrace 0. Non-mesa ground is capped at a hill terrace (the highest one that keeps every mesa MESA_OVER_HILL
## voxels taller), and ground within MESA_VALLEY_R cells of a mesa is capped at MESA_VALLEY_TERRACE, so mesas are the tallest
## massing and valleys run between them. Terrace values are discrete, so every height step stays 0 or >= ISLAND_STEP_MIN.
##
## Regions: 6-9 centres, each tagged with one of the 6 kinds (Style.REGION_*), all 6 kinds always present. Every land cell
## belongs to the nearest centre (warped distance + a kind bias: mesa cells favour RUINED_HILL, rims favour CLIFF_TERRACES,
## non-mesa ground avoids RUINED_HILL). Output goes into the island: mesa_ids, mesa_info, region_ids, region_kinds,
## region_names, region_centres, region_centre_kinds, lowland_h.

const Style = preload("res://data/world/overworld_style.gd")
const Config = preload("res://data/world/overworld_debug_config.gd")

var _isl: OverworldIsland
var _nx := 0
var _nz := 0
var _total := 0
var _rng := RandomNumberGenerator.new()
var _seed := 0
var _coast := PackedInt32Array()    # 4-way distance to the nearest sea cell, 1 on the rim
var _edge := PackedInt32Array()     # mesa cells: 4-way distance to the nearest non-mesa cell (1 = rim); 0 elsewhere
var _dmesa := PackedInt32Array()    # all cells: 4-way distance to the nearest mesa cell, 0 on a mesa; -1 when there is none
var _mesa := PackedByteArray()      # 0 = none, 1.. = mesa number
var _lowland := 0
var _covered := PackedByteArray()   # per mesa number: 1 once a RUINED_HILL / CLIFF_TERRACES centre sits on it


## Runs on `isl` (already cropped and measured). Changes isl.heights_vox, isl.terrace, isl.terrace_counts and fills the mesa
## and region fields.
static func apply(isl: OverworldIsland, base_seed: int) -> void:
	var m := OverworldMesas.new()
	m._run(isl, base_seed)


func _run(isl: OverworldIsland, base_seed: int) -> void:
	_isl = isl
	_nx = isl.nx
	_nz = isl.nz
	_total = _nx * _nz
	_seed = base_seed ^ Style.MESA_SALT
	_rng.seed = _seed
	_lowland = isl.terrace_heights[mini(Style.MESA_VALLEY_TERRACE, isl.terrace_heights.size() - 1)]
	isl.lowland_h = _lowland
	var t := Time.get_ticks_usec()
	_coast = _dist(isl.land, 0)
	_mesa.resize(_total)
	_mesa.fill(0)
	_dmesa.resize(_total)
	_dmesa.fill(-1)
	isl.mesa_info.clear()
	_place_mesas()
	t = isl._lap("mesas", t)
	_apply_heights()
	t = isl._lap("mesa_heights", t)
	_assign_regions()
	isl._lap("regions", t)
	isl.mesa_ids = _mesa


# --- mesas -----------------------------------------------------------------------------------------

func _place_mesas() -> void:
	var box := _isl.box
	var count := _rng.randi_range(Style.MESA_COUNT_MIN, Style.MESA_COUNT_MAX)
	var centres: Array[Vector2] = []
	var radii: Array[float] = []
	for k in count:
		var rx := maxf(Style.MESA_MIN_R, float(box.size.x) * Style.MESA_RX_FRAC * _rng.randf_range(0.85, 1.15))
		var rz := maxf(Style.MESA_MIN_R, float(box.size.y) * Style.MESA_RZ_FRAC * _rng.randf_range(0.85, 1.15))
		var warp_a := _noise(_seed + 10 + k * 3, Style.MESA_WARP_FREQ)
		var warp_b := _noise(_seed + 11 + k * 3, Style.MESA_WARP_FREQ)
		var rag := _noise(_seed + 12 + k * 3, Style.MESA_WARP_FREQ * 2.2)
		var done := false
		var scale := 1.0
		for _attempt in 3:
			var best := PackedInt32Array()
			var best_score := -1.0e20
			for _try in Style.MESA_TRIES:
				var c := _candidate(k, box)
				var ci := int(c.y) * _nx + int(c.x)
				if _isl.land[ci] == 0 or _coast[ci] < Style.MESA_COAST_MARGIN + 2:
					continue
				var score := float(_coast[ci]) * 0.1
				if k > 0:
					var mind := 1.0e9
					for j in centres.size():
						mind = minf(mind, c.distance_to(centres[j]) - radii[j])
					score = mind
				if score <= best_score:
					continue
				var cells := _raster(c, rx * scale, rz * scale, warp_a, warp_b, rag)
				if cells.is_empty():
					continue
				best = cells
				best_score = score
			if not best.is_empty():
				var id := _commit(best, k)
				var cx := 0.0
				var cz := 0.0
				for i in best:
					cx += float(i % _nx)
					cz += float(i / _nx)
				centres.append(Vector2(cx / best.size(), cz / best.size()))
				radii.append(0.5 * (rx + rz) * scale)
				_isl.mesa_info[id - 1]["centre"] = Vector2i(roundi(centres[-1].x), roundi(centres[-1].y))
				_isl.mesa_info[id - 1]["radius"] = radii[-1]
				done = true
				break
			scale *= 0.8
		if not done and Config.PRINT_TIMING:
			print("[overworld] mesa %d: no room, skipped" % k)


## Candidate centre for mesa k: the first one in the east part of the island, the others anywhere.
func _candidate(k: int, box: Rect2i) -> Vector2:
	var fx := _rng.randf_range(0.72, 0.88) if k == 0 else _rng.randf_range(0.10, 0.90)
	var fz := _rng.randf_range(0.30, 0.70) if k == 0 else _rng.randf_range(0.12, 0.88)
	return Vector2(floorf(box.position.x + fx * box.size.x), floorf(box.position.y + fz * box.size.y))


## Cells of a warped ellipse around c, clipped and cleaned. Empty when it does not fit (too small after the clip, or closer
## than MESA_GAP to a placed mesa).
func _raster(c: Vector2, rx: float, rz: float, warp_a: FastNoiseLite, warp_b: FastNoiseLite, rag: FastNoiseLite) -> PackedInt32Array:
	var mask := PackedByteArray()
	mask.resize(_total)
	var x_lo := maxi(int(c.x - rx * 1.6), 1)
	var x_hi := mini(int(c.x + rx * 1.6), _nx - 2)
	var z_lo := maxi(int(c.y - rz * 1.6), 1)
	var z_hi := mini(int(c.y + rz * 1.6), _nz - 2)
	var any_mesa := _has_mesa()
	var n := 0
	for iz in range(z_lo, z_hi + 1):
		for ix in range(x_lo, x_hi + 1):
			var i := iz * _nx + ix
			if _isl.land[i] == 0 or _mesa[i] != 0 or _coast[i] < Style.MESA_COAST_MARGIN:
				continue
			var px := float(ix) + 0.5
			var pz := float(iz) + 0.5
			var u := (px - c.x) / rx + Style.MESA_WARP_AMP * warp_a.get_noise_2d(px, pz)
			var v := (pz - c.y) / rz + Style.MESA_WARP_AMP * warp_b.get_noise_2d(px, pz)
			if sqrt(u * u + v * v) + Style.MESA_RAG_AMP * rag.get_noise_2d(px, pz) < 1.0:
				if any_mesa and _dmesa[i] >= 0 and _dmesa[i] < Style.MESA_GAP:
					return PackedInt32Array()
				mask[i] = 1
				n += 1
	var nominal := PI * rx * rz
	if float(n) < Style.MESA_MIN_FILL * nominal:
		return PackedInt32Array()
	for _r in 3:
		n -= _peel(mask)
	n -= _keep_largest(mask)
	if float(n) < Style.MESA_MIN_FILL * nominal:
		return PackedInt32Array()
	var cells := PackedInt32Array()
	for i in _total:
		if mask[i] == 1:
			cells.append(i)
	return cells


func _has_mesa() -> bool:
	return not _isl.mesa_info.is_empty()


## Marks `cells` as mesa k + 1 and refreshes the distance fields. Returns the mesa number.
func _commit(cells: PackedInt32Array, k: int) -> int:
	var id := _isl.mesa_info.size() + 1
	for i in cells:
		_mesa[i] = id
	var rise := _rng.randi_range(Style.MESA_RISE_MIN, Style.MESA_RISE_MAX)
	_isl.mesa_info.append({"cells": cells.size(), "rise": rise, "top": 0, "ledges": 0, "index": k})
	var on := PackedByteArray()
	on.resize(_total)
	for i in _total:
		on[i] = 1 if _mesa[i] != 0 else 0
	_dmesa = _dist(on, 1)
	return id


## A mesa cell stays only when it lies in a 2x2 block of cells of the same mask. Returns the number removed.
func _peel(mask: PackedByteArray) -> int:
	var out := mask.duplicate()
	var removed := 0
	for iz in _nz:
		for ix in _nx:
			var i := iz * _nx + ix
			if mask[i] == 0:
				continue
			if not _in_block(mask, ix, iz):
				out[i] = 0
				removed += 1
	for i in _total:
		mask[i] = out[i]
	return removed


func _on(mask: PackedByteArray, ix: int, iz: int) -> bool:
	return ix >= 0 and iz >= 0 and ix < _nx and iz < _nz and mask[iz * _nx + ix] == 1


func _in_block(mask: PackedByteArray, ix: int, iz: int) -> bool:
	for oz in range(-1, 1):
		for ox in range(-1, 1):
			if _on(mask, ix + ox, iz + oz) and _on(mask, ix + ox + 1, iz + oz) and _on(mask, ix + ox, iz + oz + 1) and _on(mask, ix + ox + 1, iz + oz + 1):
				return true
	return false


## Keeps the biggest 4-connected piece of the mask (first found wins a tie). Returns the number of cells removed.
func _keep_largest(mask: PackedByteArray) -> int:
	var label := PackedInt32Array()
	label.resize(_total)
	label.fill(-1)
	var sizes: Array[int] = []
	var queue := PackedInt32Array()
	for start in _total:
		if mask[start] == 0 or label[start] != -1:
			continue
		var id := sizes.size()
		queue.clear()
		queue.append(start)
		label[start] = id
		var head := 0
		while head < queue.size():
			var i := queue[head]
			head += 1
			for j in _nb4(i):
				if mask[j] == 1 and label[j] == -1:
					label[j] = id
					queue.append(j)
		sizes.append(queue.size())
	if sizes.size() <= 1:
		return 0
	var best := 0
	for k in sizes.size():
		if sizes[k] > sizes[best]:
			best = k
	var removed := 0
	for i in _total:
		if mask[i] == 1 and label[i] != best:
			mask[i] = 0
			removed += 1
	return removed


# --- heights ---------------------------------------------------------------------------------------

func _apply_heights() -> void:
	var isl := _isl
	var th := isl.terrace_heights
	# Highest terrace that still leaves every mesa MESA_OVER_HILL voxels taller at the largest rise.
	var hill_cap := 0
	for k in th.size():
		if th[k] <= _lowland + Style.MESA_RISE_MAX - Style.MESA_OVER_HILL:
			hill_cap = k
	hill_cap = maxi(hill_cap, mini(Style.MESA_VALLEY_TERRACE, th.size() - 1))
	var valley_cap := mini(Style.MESA_VALLEY_TERRACE, th.size() - 1)
	var hill_top: int = th[hill_cap]
	for i in _total:
		if isl.land[i] == 0 or _mesa[i] != 0:
			continue
		var k: int = mini(isl.terrace[i], hill_cap)
		if _dmesa[i] >= 0 and _dmesa[i] <= Style.MESA_VALLEY_R:
			k = mini(k, valley_cap)
		isl.terrace[i] = k
		isl.heights_vox[i] = th[k]
	# Mesa tops.
	for m in isl.mesa_info.size():
		var info: Dictionary = isl.mesa_info[m]
		var top := maxi(_lowland + int(info["rise"]), hill_top + Style.MESA_OVER_HILL)
		info["top"] = top
		info["rise"] = top - _lowland
	for i in _total:
		if _mesa[i] != 0:
			isl.heights_vox[i] = int(isl.mesa_info[_mesa[i] - 1]["top"])
			isl.terrace[i] = 255
	var on := PackedByteArray()
	on.resize(_total)
	for i in _total:
		on[i] = 1 if _mesa[i] != 0 else 0
	_edge = _dist(on, 0)
	for i in _total:
		if _mesa[i] == 0:
			_edge[i] = 0
	_ledges()
	for k in isl.terrace_counts.size():
		isl.terrace_counts[k] = 0
	for i in _total:
		if isl.land[i] == 1 and isl.terrace[i] != 255:
			isl.terrace_counts[isl.terrace[i]] += 1


## 0..MESA_LEDGE_MAX ledges per mesa: rim band (MESA_LEDGE_W cells) over one arc, lowered by MESA_LEDGE_DROP_MIN..MAX.
## Skipped when the ledge would sit less than ISLAND_STEP_MIN above the lowland. Pieces without a 2x2 block go back to the top.
func _ledges() -> void:
	var isl := _isl
	for m in isl.mesa_info.size():
		var info: Dictionary = isl.mesa_info[m]
		var centre: Vector2i = info["centre"]
		var top: int = info["top"]
		var n_ledges := _rng.randi_range(1, Style.MESA_LEDGE_MAX)
		var made := 0
		for _l in n_ledges:
			var drop := _rng.randi_range(Style.MESA_LEDGE_DROP_MIN, Style.MESA_LEDGE_DROP_MAX)
			var a0 := _rng.randf_range(-PI, PI)
			if top - drop - _lowland < Style.ISLAND_STEP_MIN:
				continue
			var mask := PackedByteArray()
			mask.resize(_total)
			for i in _total:
				if _mesa[i] != m + 1 or _edge[i] > Style.MESA_LEDGE_W or isl.heights_vox[i] != top:
					continue
				var ang := atan2(float(i / _nx - centre.y), float(i % _nx - centre.x))
				if absf(wrapf(ang - a0, -PI, PI)) <= Style.MESA_LEDGE_ARC * 0.5 and not _next_to_lower(i, top):
					mask[i] = 1
			for _r in 2:
				_peel(mask)
			var got := 0
			for i in _total:
				if mask[i] == 1:
					isl.heights_vox[i] = top - drop
					got += 1
			if got > 0:
				made += 1
		info["ledges"] = made


## true when a 4-way neighbour of cell i is a ledge (a height other than `top` on the same mesa). Keeps two ledges of different
## drops from touching, so no step is smaller than ISLAND_STEP_MIN.
func _next_to_lower(i: int, top: int) -> bool:
	for j in _nb4(i):
		if _mesa[j] == _mesa[i] and _isl.heights_vox[j] != top:
			return true
	return false


# --- regions ---------------------------------------------------------------------------------------

func _assign_regions() -> void:
	var isl := _isl
	_covered.resize(isl.mesa_info.size() + 1)
	_covered.fill(0)
	var land_cells := PackedInt32Array()
	for i in _total:
		if isl.land[i] == 1:
			land_cells.append(i)
	var target := _rng.randi_range(Style.REGION_COUNT_MIN, Style.REGION_COUNT_MAX)
	var kinds: Array[int] = [Style.REGION_RUINED_HILL, Style.REGION_CLIFF_TERRACES, Style.REGION_VILLAGE_BASIN,
			Style.REGION_RIVER_VALLEY, Style.REGION_DEEP_FOREST, Style.REGION_LAVENDER_GROVE]
	var extra: Array[int] = [Style.REGION_DEEP_FOREST, Style.REGION_LAVENDER_GROVE, Style.REGION_RIVER_VALLEY,
			Style.REGION_VILLAGE_BASIN, Style.REGION_RUINED_HILL, Style.REGION_DEEP_FOREST, Style.REGION_LAVENDER_GROVE]
	# One RUINED_HILL / CLIFF_TERRACES centre per mesa at least (the first two are in the base list).
	for m in maxi(_isl.mesa_info.size() - 2, 0):
		kinds.append(Style.REGION_RUINED_HILL if m % 2 == 0 else Style.REGION_CLIFF_TERRACES)
	while kinds.size() < target:
		kinds.append(extra[_rng.randi_range(0, extra.size() - 1)])
	var centres: Array[Vector2i] = []
	var centre_cells: Array[int] = []
	for kind in kinds:
		var cell := _pick_centre(kind, land_cells, centre_cells)
		if _mesa[cell] != 0 and (kind == Style.REGION_RUINED_HILL or kind == Style.REGION_CLIFF_TERRACES):
			_covered[_mesa[cell]] = 1
		centre_cells.append(cell)
		centres.append(Vector2i(cell % _nx, cell / _nx))
	isl.region_centres = centres
	isl.region_centre_kinds = kinds
	# Names: each kind's list shuffled once, handed out in centre order.
	var pools: Array = []
	for k in Style.REGION_KIND_NAMES.size():
		var list: Array = (Style.REGION_KIND_NAMES[k] as Array).duplicate()
		for a in range(list.size() - 1, 0, -1):
			var b := _rng.randi_range(0, a)
			var tmp: Variant = list[a]
			list[a] = list[b]
			list[b] = tmp
		pools.append(list)
	var used: Array[int] = [0, 0, 0, 0, 0, 0]
	isl.region_names.clear()
	for kind in kinds:
		var pool: Array = pools[kind]
		isl.region_names.append(str(pool[used[kind] % pool.size()]))
		used[kind] += 1
	# Voronoi with warped distance and kind bias.
	var wx := _noise(_seed + 40, Style.REGION_WARP_FREQ)
	var wz := _noise(_seed + 41, Style.REGION_WARP_FREQ)
	isl.region_ids.resize(_total)
	isl.region_ids.fill(-1)
	isl.region_kinds.resize(_total)
	isl.region_kinds.fill(255)
	for i in land_cells:
		var ix := i % _nx
		var iz := i / _nx
		var p := Vector2(float(ix) + Style.REGION_WARP_AMP * wx.get_noise_2d(ix, iz), float(iz) + Style.REGION_WARP_AMP * wz.get_noise_2d(ix, iz))
		var best := -1
		var best_c := 1.0e20
		for r in centres.size():
			var c := p.distance_to(Vector2(centres[r])) + _bias(kinds[r], i)
			if c < best_c:
				best_c = c
				best = r
		isl.region_ids[i] = best
		isl.region_kinds[i] = kinds[best]
	for r in centres.size():
		var ci: int = centre_cells[r]
		isl.region_ids[ci] = r
		isl.region_kinds[ci] = kinds[r]


## Cost added to the distance from a cell to a centre of `kind`.
func _bias(kind: int, i: int) -> float:
	var on_mesa := _mesa[i] != 0
	if on_mesa:
		if kind == Style.REGION_RUINED_HILL:
			return -Style.REGION_BIAS if _edge[i] >= 3 else 0.0
		if kind == Style.REGION_CLIFF_TERRACES:
			return -Style.REGION_BIAS if _edge[i] <= Style.MESA_LEDGE_W else 0.0
		return Style.REGION_MESA_PENALTY
	if kind == Style.REGION_RUINED_HILL:
		return Style.REGION_RUIN_LOW_PENALTY
	if kind == Style.REGION_CLIFF_TERRACES and (_dmesa[i] < 0 or _dmesa[i] > Style.MESA_VALLEY_R):
		return Style.REGION_BIAS
	return 0.0


## Best sampled cell for a centre of `kind`; rules loosen (relax 0..2) until some sample qualifies.
func _pick_centre(kind: int, land_cells: PackedInt32Array, taken: Array[int]) -> int:
	var samples := PackedInt32Array()
	for _s in Style.REGION_TRIES:
		samples.append(land_cells[_rng.randi_range(0, land_cells.size() - 1)])
	for relax in 3:
		var best := -1
		var best_s := -1.0e20
		for i in samples:
			if taken.has(i):
				continue
			var s := _eligible(kind, i, relax)
			if s < -1.0e19:
				continue
			var mind := Style.REGION_SPACING_CAP
			for c in taken:
				mind = minf(mind, Vector2(i % _nx, i / _nx).distance_to(Vector2(c % _nx, c / _nx)))
			s += Style.REGION_SPACING_W * mind + _rng.randf() * Style.REGION_JITTER
			if s > best_s:
				best_s = s
				best = i
		if best >= 0:
			return best
	return land_cells[0]


## Score of cell i as a centre of `kind`, -1e20 when it does not qualify.
func _eligible(kind: int, i: int, relax: int) -> float:
	var NO := -1.0e20
	var mesa := _mesa[i] != 0
	var dm := _dmesa[i]
	var co := _coast[i]
	match kind:
		Style.REGION_RUINED_HILL:
			if mesa and (_edge[i] >= 3 or relax >= 1):
				return float(_edge[i]) * 0.3 + _cover_bonus(i)
			return 0.0 if relax >= 2 else NO
		Style.REGION_CLIFF_TERRACES:
			if mesa and (_edge[i] <= Style.MESA_LEDGE_W or relax >= 1):
				return _cover_bonus(i)
			return 0.0 if relax >= 2 else NO
		Style.REGION_RIVER_VALLEY:
			if mesa:
				return NO
			var lo := 3 if relax == 0 else 2
			var hi := 6 if relax == 0 else 9
			if relax < 2 and (dm < lo or dm > hi or co < 3):
				return NO
			return -_between(i) * 3.0
		Style.REGION_VILLAGE_BASIN:
			if mesa:
				return NO
			var need_d := 4 if relax == 0 else 2
			var need_c := 6 if relax == 0 else 4
			if relax < 2 and (dm < need_d or co < need_c):
				return NO
			return _flat_fraction(i, 4) * 12.0
		Style.REGION_LAVENDER_GROVE:
			if mesa:
				return NO
			if relax == 0 and (dm < 3 or co < 4):
				return NO
			return 0.0
		_:
			if mesa:
				return NO
			var need := 6 if relax == 0 else 3
			if relax < 2 and (dm < need or co < 4):
				return NO
			return float(dm) * 0.5
	return NO


## Bonus for a mesa cell whose mesa has no RUINED_HILL / CLIFF_TERRACES centre yet.
func _cover_bonus(i: int) -> float:
	return 100.0 if _mesa[i] != 0 and _covered[_mesa[i]] == 0 else 0.0


## Sum of the two smallest (distance to mesa centre / mesa radius): small between two mesas.
func _between(i: int) -> float:
	var p := Vector2(i % _nx, i / _nx)
	var g1 := 1.0e9
	var g2 := 1.0e9
	for info: Dictionary in _isl.mesa_info:
		var g := p.distance_to(Vector2(info["centre"] as Vector2i)) / maxf(float(info["radius"]), 1.0)
		if g < g1:
			g2 = g1
			g1 = g
		elif g < g2:
			g2 = g
	if g2 > 1.0e8:
		g2 = g1 + 1.0
	return g1 + g2


## Share of land cells in the (2r+1)^2 window around i with the same height as i.
func _flat_fraction(i: int, r: int) -> float:
	var ix := i % _nx
	var iz := i / _nx
	var h := _isl.heights_vox[i]
	var same := 0
	var all := 0
	for dz in range(-r, r + 1):
		for dx in range(-r, r + 1):
			all += 1
			var jx := ix + dx
			var jz := iz + dz
			if jx >= 0 and jz >= 0 and jx < _nx and jz < _nz and _isl.heights_vox[jz * _nx + jx] == h:
				same += 1
	return float(same) / float(all)


# --- helpers ---------------------------------------------------------------------------------------

static func _noise(noise_seed: int, freq: float) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = noise_seed
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_type = FastNoiseLite.FRACTAL_NONE
	return n


## 4-way distance from the nearest cell whose mask value is `source_value` (0 on the sources). -1 when there is no source.
func _dist(mask: PackedByteArray, source_value: int) -> PackedInt32Array:
	var d := PackedInt32Array()
	d.resize(_total)
	d.fill(-1)
	var queue := PackedInt32Array()
	for i in _total:
		if mask[i] == source_value:
			d[i] = 0
			queue.append(i)
	var head := 0
	while head < queue.size():
		var i := queue[head]
		head += 1
		for j in _nb4(i):
			if d[j] == -1:
				d[j] = d[i] + 1
				queue.append(j)
	return d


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
