class_name OverworldIsland
extends RefCounted
## Step 2a: island mask + base height. Pure logic (RefCounted), no nodes. It knows nothing about rooms, nodes or paths:
## the only inputs are a grid size and a seed. Same (nx, nz, seed) gives the same island (noise seeds = seed ^ Style.ISLAND_SALT).
## Tunables: data/world/overworld_style.gd, ISLAND_*.
##
## Mask: a distorted ellipse (long axis X = the layer axis, ISLAND_ASPECT : 1). The sample position is domain-warped, the
## radius limit gets angular lobes, and fine noise roughens the rim. Then, until nothing changes: cells that are not part of
## any 2x2 block of land are peeled (spurs, 1-wide necks and ridges), only the biggest 4-connected piece is kept, and holes
## the sea cannot reach become land. Finally the arrays are cropped to the land box (+1 cell of sea): `crop_origin` is the
## number of cells cut from the west / north edge, add it to the caller's grid origin.
##
## Base height (voxels above the level-0 plane, Style.ISLAND_BASE_H = lowland): a low continental swell (grows with the
## distance to the coast) plus rolling fbm hills (calm near the coast), snapped DOWN to one of ISLAND_TERRACES terrace
## heights whose steps are seeded ISLAND_STEP_MIN..ISLAND_STEP_MAX voxels. The terrace index is smoothed (3x3 mode) and
## flat patches under ISLAND_MIN_TERRACE_CELLS join their neighbour, so every height change between two neighbouring
## cells is at least STEP_MIN voxels: vertical faces, never slopes.
##
## Step 2b (overworld_mesas.gd, run at the end of build): 2-4 flat-topped mesas with vertical faces, valleys between them,
## and 6-9 tagged regions. Fills mesa_ids / mesa_info / region_* and rewrites heights_vox and terrace.
##
## Step 2c (overworld_water.gd, run after the mesas): 1-2 rivers from mesa feet through the valleys to the rim, 1-3 ponds,
## surface materials. Carves heights_vox (water sits below its banks) and fills water / water_kind / surface_mat / rivers / ponds.
##
## Output arrays are row-major, index = iz * nx + ix, after the crop.

const Style = preload("res://data/world/overworld_style.gd")
const Debug = preload("res://scripts/world/debug/overworld_debug.gd")
const Config = preload("res://data/world/overworld_debug_config.gd")

var nx := 0
var nz := 0
var land := PackedByteArray()            # 1 = land
var terrace := PackedByteArray()         # terrace index per land cell, 255 off land
var heights_vox := PackedInt32Array()    # top height in voxels above the level-0 plane, -1 off land
var terrace_heights: Array[int] = []     # height of each terrace index
var terrace_counts: Array[int] = []      # land cells per terrace index
var crop_origin := Vector2i.ZERO         # cells cut from the west / north of the generated grid
var box := Rect2i()                      # land cells' box (end exclusive); the whole grid after the crop minus the sea margin
var count := 0                           # land cells
var components := 0                      # 4-connected land pieces (must be 1)
var peeled := 0                          # cells removed as spurs / necks
var dropped := 0                         # cells removed as separate pieces
var holes := 0                           # sea cells turned into land
var clean_rounds := 0
var border_land := 0                     # land cells on the grid border (must be 0)
var merged_cells := 0                    # cells moved to a neighbouring terrace (smoothing + small patches)
var mesa_ids := PackedByteArray()        # 0 = no mesa, 1.. = mesa number (step 2b)
var mesa_info: Array[Dictionary] = []    # per mesa: {cells, rise, top, ledges, index, centre: Vector2i, radius}
var lowland_h := 0                       # voxel height of the lowland (terrace 0)
var region_ids := PackedInt32Array()     # per cell: index into region_names / region_centres, -1 off land
var region_kinds := PackedByteArray()    # per cell: Style.REGION_* kind, 255 off land
var region_names: Array[String] = []     # one per region centre
var region_centres: Array[Vector2i] = [] # cell of each centre (island index space)
var region_centre_kinds: Array[int] = []
var water := PackedByteArray()           # 1 = water (river or pond), step 2c
var water_kind := PackedByteArray()      # 0 none, 1 river, 2 pond
var surface_mat := PackedByteArray()     # OverworldVoxel material of the top voxel per land cell (GRASS / STONE / WATER), 0 off land
var rivers: Array[Dictionary] = []       # per river: {index, path, surface, source, mouth, reaches_rim, cells, max_width, end_surface}
var ponds: Array[Dictionary] = []        # per pond: {index, centre, cells, surface, depth, region_kind}
var stage_ms := {}                       # stage name -> ms, in call order
var build_ms := 0.0

var _idx := PackedByteArray()            # working terrace index, same layout as land


## Builds an island on a grid of grid_nx x grid_nz cells. Aspect is ISLAND_ASPECT along X when grid_nx / grid_nz is about that too.
static func build(grid_nx: int, grid_nz: int, island_seed: int) -> OverworldIsland:
	var t_all := Time.get_ticks_usec()
	var r := OverworldIsland.new()
	r.nx = grid_nx
	r.nz = grid_nz
	var base_seed := island_seed ^ Style.ISLAND_SALT
	var t := Time.get_ticks_usec()
	r._make_mask(base_seed)
	t = r._lap("mask", t)
	r._clean_mask()
	t = r._lap("cleanup", t)
	r._make_heights(base_seed)
	t = r._lap("heights", t)
	r._crop()
	r._lap("crop", t)
	r._measure()
	OverworldMesas.apply(r, base_seed)
	OverworldWater.apply(r, base_seed)
	r.build_ms = float(Time.get_ticks_usec() - t_all) / 1000.0
	return r


## true when the cell (index space of this island, after the crop) is land.
func is_land_at(ix: int, iz: int) -> bool:
	return ix >= 0 and iz >= 0 and ix < nx and iz < nz and land[iz * nx + ix] == 1


## SHA-256 over size, land and heights.
func content_hash() -> String:
	return Debug.hash_variant([nx, nz, land, heights_vox, mesa_ids, region_ids, water, water_kind, surface_mat])


## Height colour ramp for the debug view: blue (low) through green and yellow to red (high).
static func ramp_color(h_vox: int) -> Color:
	var t := clampf(float(h_vox - Style.ISLAND_BASE_H) / float(maxi(Style.ISLAND_RAMP_MAX_H - Style.ISLAND_BASE_H, 1)), 0.0, 1.0)
	return Color.from_hsv(lerpf(0.60, 0.0, t), 0.75, 0.95)


@warning_ignore("integer_division")
func print_summary() -> void:
	var parts := PackedStringArray()
	for k in terrace_heights.size():
		parts.append("%d:%d@%d" % [k, terrace_counts[k], terrace_heights[k]])
	print("island: %d x %d cells (cropped, origin +%d,+%d), land %d (%.1f%%), box %d x %d (aspect %.2f)" % [
			nx, nz, crop_origin.x, crop_origin.y, count, 100.0 * count / maxf(nx * nz, 1.0), box.size.x, box.size.y,
			float(box.size.x) / maxf(box.size.y, 1.0)])
	print("island: pieces %d (must be 1), peeled %d, dropped %d, holes filled %d, cleanup rounds %d, border land %d (must be 0)" % [
			components, peeled, dropped, holes, clean_rounds, border_land])
	print("island: terraces idx:cells@height_vox  %s, cells moved by smoothing %d" % [" ".join(parts), merged_cells])
	var mp := PackedStringArray()
	for m in mesa_info.size():
		mp.append("#%d %d cells top %d (rise %d) ledges %d" % [m + 1, mesa_info[m]["cells"], mesa_info[m]["top"], mesa_info[m]["rise"], mesa_info[m]["ledges"]])
	print("island: %d mesas, lowland %d vox: %s" % [mesa_info.size(), lowland_h, " | ".join(mp)])
	var rp := PackedStringArray()
	for r in region_names.size():
		rp.append("%s(%s)" % [region_names[r], Style.REGION_KEY_NAMES[region_centre_kinds[r]]])
	print("island: %d regions: %s" % [region_names.size(), ", ".join(rp)])
	var wn := 0
	var stone_n := 0
	for i in nx * nz:
		wn += water[i]
		if surface_mat[i] == OverworldVoxel.STONE:
			stone_n += 1
	var wp := PackedStringArray()
	for rv in rivers:
		wp.append("#%d len %d, %d cells, width<=%d, mouth %s%s" % [int(rv["index"]) + 1, (rv["path"] as PackedInt32Array).size(), rv["cells"], rv["max_width"],
				str(Vector2i(int(rv["mouth"]) % nx, int(rv["mouth"]) / nx)), " (rim)" if rv["reaches_rim"] else " (NOT rim)"])
	print("island: water %d cells, %d rivers: %s | %d ponds, stone %d cells" % [wn, rivers.size(), " | ".join(wp), ponds.size(), stone_n])
	print("island: hash %s, %.1f ms" % [content_hash().substr(0, 12), build_ms])


# --- stages ----------------------------------------------------------------------------------------

func _lap(stage_name: String, t0: int) -> int:
	var now := Time.get_ticks_usec()
	var ms := float(now - t0) / 1000.0
	stage_ms[stage_name] = ms
	if Config.PRINT_TIMING:
		print("[overworld] island %-10s %8.1f ms" % [stage_name, ms])
	return now


static func _noise(noise_seed: int, freq: float, octaves: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = noise_seed
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_type = FastNoiseLite.FRACTAL_FBM if octaves > 1 else FastNoiseLite.FRACTAL_NONE
	n.fractal_octaves = octaves
	return n


## Distorted ellipse. Noise is sampled in grid cell coordinates, so the shape does not depend on where the grid sits in the world.
func _make_mask(base_seed: int) -> void:
	var warp_a := _noise(base_seed + 1, Style.ISLAND_WARP_FREQ, 2)
	var warp_b := _noise(base_seed + 2, Style.ISLAND_WARP_FREQ, 2)
	var lobes := _noise(base_seed + 3, 1.0, 2)
	var rag := _noise(base_seed + 4, Style.ISLAND_RAG_FREQ, 2)
	var rx := float(nx) * 0.5 * Style.ISLAND_FILL
	var rz := minf(float(nz) * 0.5 * Style.ISLAND_FILL, rx / Style.ISLAND_ASPECT)
	var cx := float(nx) * 0.5
	var cz := float(nz) * 0.5
	land.resize(nx * nz)
	land.fill(0)
	# The outer ring is always sea, so the mask never meets the border.
	for iz in range(1, nz - 1):
		for ix in range(1, nx - 1):
			var px := float(ix) + 0.5
			var pz := float(iz) + 0.5
			var u := (px - cx) / rx + Style.ISLAND_WARP_AMP * warp_a.get_noise_2d(px, pz)
			var v := (pz - cz) / rz + Style.ISLAND_WARP_AMP * warp_b.get_noise_2d(px, pz)
			var e := sqrt(u * u + v * v)
			var ang := atan2(v, u)
			var lobe := lobes.get_noise_2d(cos(ang) * Style.ISLAND_LOBE_RADIUS, sin(ang) * Style.ISLAND_LOBE_RADIUS)
			var limit := 1.0 + Style.ISLAND_LOBE_AMP * lobe
			var rough := Style.ISLAND_RAG_AMP * rag.get_noise_2d(px, pz)
			if e + rough < limit:
				land[iz * nx + ix] = 1


## Peel thin cells, keep one piece, fill holes; repeat until a round changes nothing.
func _clean_mask() -> void:
	for round_i in Style.ISLAND_CLEAN_ROUNDS:
		var changed := 0
		var p := _peel_thin()
		var d := _keep_largest()
		var h := _fill_holes()
		peeled += p
		dropped += d
		holes += h
		changed = p + d + h
		clean_rounds = round_i + 1
		if changed == 0:
			break


## A land cell stays only when it lies in at least one 2x2 block of land. Removes spurs, 1-wide necks and 1-wide diagonal ridges.
func _peel_thin() -> int:
	var removed := 0
	var out := land.duplicate()
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if land[i] == 0:
				continue
			if not _in_block(ix, iz):
				out[i] = 0
				removed += 1
	land = out
	return removed


func _on(ix: int, iz: int) -> bool:
	return ix >= 0 and iz >= 0 and ix < nx and iz < nz and land[iz * nx + ix] == 1


func _in_block(ix: int, iz: int) -> bool:
	for oz in range(-1, 1):
		for ox in range(-1, 1):
			if _on(ix + ox, iz + oz) and _on(ix + ox + 1, iz + oz) and _on(ix + ox, iz + oz + 1) and _on(ix + ox + 1, iz + oz + 1):
				return true
	return false


## Keeps the biggest 4-connected piece (first found wins a tie). Returns the number of cells removed.
func _keep_largest() -> int:
	var label := _label_pieces()
	var sizes: Array[int] = label["sizes"]
	if sizes.size() <= 1:
		return 0
	var best := 0
	for k in sizes.size():
		if sizes[k] > sizes[best]:
			best = k
	var labels: PackedInt32Array = label["labels"]
	var removed := 0
	for i in nx * nz:
		if land[i] == 1 and labels[i] != best:
			land[i] = 0
			removed += 1
	return removed


## {labels: PackedInt32Array (-1 = sea), sizes: Array[int]}. Pieces are numbered in scan order.
func _label_pieces() -> Dictionary:
	var total := nx * nz
	var labels := PackedInt32Array()
	labels.resize(total)
	labels.fill(-1)
	var sizes: Array[int] = []
	var queue := PackedInt32Array()
	for start in total:
		if land[start] == 0 or labels[start] != -1:
			continue
		var id := sizes.size()
		queue.clear()
		queue.append(start)
		labels[start] = id
		var head := 0
		while head < queue.size():
			var i := queue[head]
			head += 1
			for j in _neighbours4(i):
				if land[j] == 1 and labels[j] == -1:
					labels[j] = id
					queue.append(j)
		sizes.append(queue.size())
	return {"labels": labels, "sizes": sizes}


## Sea cells (4-way) not reachable from the grid border become land. Returns the number of cells filled.
@warning_ignore("integer_division")
func _fill_holes() -> int:
	var total := nx * nz
	var sea := PackedByteArray()
	sea.resize(total)
	var queue := PackedInt32Array()
	for i in total:
		var ix := i % nx
		var iz := i / nx
		if land[i] == 0 and (ix == 0 or iz == 0 or ix == nx - 1 or iz == nz - 1):
			sea[i] = 1
			queue.append(i)
	var head := 0
	while head < queue.size():
		var i := queue[head]
		head += 1
		for j in _neighbours4(i):
			if land[j] == 0 and sea[j] == 0:
				sea[j] = 1
				queue.append(j)
	var filled := 0
	for i in total:
		if land[i] == 0 and sea[i] == 0:
			land[i] = 1
			filled += 1
	return filled


## Cell indices of the (up to 4) neighbours of index i that lie inside the grid.
@warning_ignore("integer_division")
func _neighbours4(i: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var ix := i % nx
	var iz := i / nx
	if ix > 0:
		out.append(i - 1)
	if ix < nx - 1:
		out.append(i + 1)
	if iz > 0:
		out.append(i - nx)
	if iz < nz - 1:
		out.append(i + nx)
	return out


## Base height: swell + hills -> terrace index -> smoothing -> small patches merged -> heights.
func _make_heights(base_seed: int) -> void:
	var total := nx * nz
	# Terrace heights: seeded steps.
	var rng := RandomNumberGenerator.new()
	rng.seed = base_seed ^ 0x7E44
	terrace_heights.clear()
	var h: int = Style.ISLAND_BASE_H
	terrace_heights.append(h)
	for k in range(1, Style.ISLAND_TERRACES):
		h += rng.randi_range(Style.ISLAND_STEP_MIN, Style.ISLAND_STEP_MAX)
		terrace_heights.append(h)
	var dist := _coast_distance()
	var hills := _noise(base_seed + 5, Style.ISLAND_HILL_FREQ, Style.ISLAND_HILL_OCTAVES)
	var warp_x := _noise(base_seed + 6, 0.02, 1)
	var warp_z := _noise(base_seed + 7, 0.02, 1)
	_idx.resize(total)
	_idx.fill(255)
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if land[i] == 0:
				continue
			var d := float(dist[i])
			var sx := float(ix) + 7.0 * warp_x.get_noise_2d(ix, iz)
			var sz := float(iz) + 7.0 * warp_z.get_noise_2d(ix, iz)
			var n01 := hills.get_noise_2d(sx, sz) * 0.5 + 0.5
			var hill := smoothstep(Style.ISLAND_HILL_FROM, Style.ISLAND_HILL_TO, n01) * Style.ISLAND_HILL_AMP
			var calm := smoothstep(0.0, Style.ISLAND_COAST_CALM, d - 1.0)
			var swell := Style.ISLAND_CONT_RISE * smoothstep(0.0, Style.ISLAND_CONT_FALLOFF, d)
			var rel := swell + calm * hill
			var k := 0
			for t in range(terrace_heights.size() - 1, 0, -1):
				if rel >= float(terrace_heights[t] - terrace_heights[0]):
					k = t
					break
			_idx[i] = k
	for _p in Style.ISLAND_SMOOTH_PASSES:
		merged_cells += _smooth_mode()
	merged_cells += _merge_small_patches()
	heights_vox.resize(total)
	heights_vox.fill(-1)
	terrace.resize(total)
	terrace.fill(255)
	for i in total:
		if land[i] == 1:
			terrace[i] = _idx[i]
			heights_vox[i] = terrace_heights[_idx[i]]


## Manhattan distance (4-way) from every cell to the nearest sea cell; 0 on sea, 1 on the rim.
func _coast_distance() -> PackedInt32Array:
	var total := nx * nz
	var dist := PackedInt32Array()
	dist.resize(total)
	dist.fill(-1)
	var queue := PackedInt32Array()
	for i in total:
		if land[i] == 0:
			dist[i] = 0
			queue.append(i)
	var head := 0
	while head < queue.size():
		var i := queue[head]
		head += 1
		for j in _neighbours4(i):
			if dist[j] == -1:
				dist[j] = dist[i] + 1
				queue.append(j)
	return dist


## One 3x3 mode pass over the terrace index (land cells only); a cell keeps its own index unless another one is strictly more common.
func _smooth_mode() -> int:
	var out := _idx.duplicate()
	var counts := PackedInt32Array()
	counts.resize(terrace_heights.size())
	var changed := 0
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if land[i] == 0:
				continue
			counts.fill(0)
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					if _on(ix + dx, iz + dz):
						counts[_idx[(iz + dz) * nx + ix + dx]] += 1
			var best: int = _idx[i]
			var best_n := counts[best]
			for k in counts.size():
				if counts[k] > best_n:
					best = k
					best_n = counts[k]
			if best != _idx[i]:
				out[i] = best
				changed += 1
	_idx = out
	return changed


## Flat patches (4-connected, same terrace) under ISLAND_MIN_TERRACE_CELLS take the terrace most common along their border
## (ties: the lower one). Two sweeps, because a merge can leave a new small patch.
func _merge_small_patches() -> int:
	var total := nx * nz
	var moved := 0
	var counts := PackedInt32Array()
	counts.resize(terrace_heights.size())
	for _sweep in 2:
		var seen := PackedByteArray()
		seen.resize(total)
		var queue := PackedInt32Array()
		for start in total:
			if land[start] == 0 or seen[start] == 1:
				continue
			queue.clear()
			queue.append(start)
			seen[start] = 1
			counts.fill(0)
			var head := 0
			while head < queue.size():
				var i := queue[head]
				head += 1
				for j in _neighbours4(i):
					if land[j] == 0:
						continue
					if _idx[j] == _idx[start]:
						if seen[j] == 0:
							seen[j] = 1
							queue.append(j)
					else:
						counts[_idx[j]] += 1
			if queue.size() >= Style.ISLAND_MIN_TERRACE_CELLS:
				continue
			var best := -1
			for k in counts.size():
				if counts[k] > 0 and (best == -1 or counts[k] > counts[best]):
					best = k
			if best == -1:
				continue
			for i in queue:
				_idx[i] = best
			moved += queue.size()
	return moved


## Cuts every array to the land box plus one cell of sea.
func _crop() -> void:
	var lo := Vector2i(nx, nz)
	var hi := Vector2i(-1, -1)
	for iz in nz:
		for ix in nx:
			if land[iz * nx + ix] == 1:
				lo = Vector2i(mini(lo.x, ix), mini(lo.y, iz))
				hi = Vector2i(maxi(hi.x, ix), maxi(hi.y, iz))
	if hi.x < 0:
		return   # no land at all: leave the grid as it is
	var x_from := maxi(lo.x - 1, 0)
	var z_from := maxi(lo.y - 1, 0)
	var x_to := mini(hi.x + 1, nx - 1)
	var z_to := mini(hi.y + 1, nz - 1)
	var new_nx := x_to - x_from + 1
	var new_nz := z_to - z_from + 1
	var new_land := PackedByteArray()
	var new_terrace := PackedByteArray()
	var new_heights := PackedInt32Array()
	new_land.resize(new_nx * new_nz)
	new_terrace.resize(new_nx * new_nz)
	new_heights.resize(new_nx * new_nz)
	for iz in new_nz:
		for ix in new_nx:
			var src := (iz + z_from) * nx + ix + x_from
			var dst := iz * new_nx + ix
			new_land[dst] = land[src]
			new_terrace[dst] = terrace[src]
			new_heights[dst] = heights_vox[src]
	land = new_land
	terrace = new_terrace
	heights_vox = new_heights
	crop_origin = Vector2i(x_from, z_from)
	nx = new_nx
	nz = new_nz


func _measure() -> void:
	count = 0
	border_land = 0
	var lo := Vector2i(nx, nz)
	var hi := Vector2i(-1, -1)
	terrace_counts.clear()
	for _k in terrace_heights.size():
		terrace_counts.append(0)
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if land[i] == 0:
				continue
			count += 1
			if ix == 0 or iz == 0 or ix == nx - 1 or iz == nz - 1:
				border_land += 1
			lo = Vector2i(mini(lo.x, ix), mini(lo.y, iz))
			hi = Vector2i(maxi(hi.x, ix), maxi(hi.y, iz))
			terrace_counts[terrace[i]] += 1
	box = Rect2i(lo, hi - lo + Vector2i.ONE) if hi.x >= 0 else Rect2i()
	components = (_label_pieces()["sizes"] as Array).size()
