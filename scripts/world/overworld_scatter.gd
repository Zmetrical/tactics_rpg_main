extends RefCounted
## Step 6c3: scenery ruin scatter. Pure logic (RefCounted), no nodes, no class_name (use preload / load). No random numbers (seeded integer hash).
## Input (fill the fields, then run(bases)): the island grid (nx, nz, cv = voxels per cell, h = top height in voxels per cell, land, water,
## mesa = mesa id per cell, kind = Style.REGION_* per cell) and `block` = cells already held by a site footprint, a path column or a stamped
## column (1 = held). `bases` = the scenery OverworldPrefab list. Output: `picked`, one Dictionary per ruin:
##   name, tag (variant_tag), pv (turned prefab), box (Rect2i voxel columns), origin (pivot column), floor_y, mesa, region, level (relax rung).
## Rules (Cfg in data/world/overworld_stamp.gd):
##   ground   every cell under the box is land, dry, on a mesa top (cell height = top of its mesa) or in RUINED_HILL, and all of them have the
##            same height: the prefab floor sits on the ground, every column reaches it.
##   clear    no cell under the box lies within SCATTER_CLEAR cells of `block`; the ring of cells around the box is land, dry and not lower
##            than the floor (no overhang past a rim). Relax rung 2 drops the "not lower" part.
##   spacing  SCATTER_SPACING cells between two ruins (rung 1 and 2: one less).
##   count    seeded in SCATTER_MIN .. SCATTER_MAX. Pass 1 puts one ruin on each mesa first, pass 2 fills up from the shuffled cells.
##   variant  the least used prefab of the list first, then a seeded order; rotation, mirror and the offset inside the cell are seeded hashes.
## Candidate cells are sorted by a seeded hash of the cell index: same terrain + seed = same ruins.
const Cfg = preload("res://data/world/overworld_stamp.gd")
const Style = preload("res://data/world/overworld_style.gd")

var nx := 0
var nz := 0
var cv := 4
var seed_used := 0
var h := PackedInt32Array()
var land := PackedByteArray()
var water := PackedByteArray()
var mesa := PackedByteArray()
var kind := PackedByteArray()
var block := PackedByteArray()
var picked: Array[Dictionary] = []
var want := 0                  # seeded target count
var eligible := 0              # cells that may start a ruin
var level := 0                 # relax rung reached (0 = rules as written)
var build_ms := 0.0

var _elig := PackedByteArray()
var _used := PackedByteArray()
var _mtop := PackedInt32Array()
var _variants := {}            # "name|steps|mirror" -> turned prefab


func run(bases: Array) -> void:
	var t0 := Time.get_ticks_usec()
	var total := nx * nz
	if bases.is_empty() or total <= 0 or h.size() != total or land.size() != total or water.size() != total \
			or mesa.size() != total or kind.size() != total or block.size() != total:
		return
	var sd := seed_used & 0x7fffffff
	_mtop.resize(256)
	_mtop.fill(-1)
	for i in total:
		if land[i] == 1 and mesa[i] != 0:
			_mtop[mesa[i]] = maxi(_mtop[mesa[i]], h[i])
	var near := _dilate(block, Cfg.SCATTER_CLEAR)
	_elig.resize(total)
	_elig.fill(0)
	var keys: Array[int] = []
	for i in total:
		if land[i] == 0 or water[i] == 1 or near[i] == 1:
			continue
		var on_top := mesa[i] != 0 and h[i] == _mtop[mesa[i]]
		if on_top or kind[i] == Style.REGION_RUINED_HILL:
			_elig[i] = 1
			keys.append(_hash(i, 0, 3, Cfg.SCATTER_SALT ^ sd) * total + i)
	eligible = keys.size()
	keys.sort()
	var cands: Array[int] = []
	for k in keys:
		cands.append(k % total)
	want = Cfg.SCATTER_MIN + _hash(sd, 1, 5, Cfg.SCATTER_SALT) % (Cfg.SCATTER_MAX - Cfg.SCATTER_MIN + 1)
	_used.resize(total)
	_used.fill(0)
	var uses := {}
	for b in bases:
		uses[b.name] = 0
	level = 0
	while level <= 2:
		var spacing: int = Cfg.SCATTER_SPACING if level == 0 else maxi(Cfg.SCATTER_SPACING - 1, 0)
		var strict := level < 2
		if level == 0:
			# Pass 1: one ruin per mesa, mesa numbers ascending.
			var ids := {}
			for c in cands:
				if mesa[c] != 0:
					ids[mesa[c]] = true
			var order: Array = ids.keys()
			order.sort()
			for m: int in order:
				if picked.size() >= want:
					break
				for c in cands:
					if mesa[c] == m and _try_cell(c, bases, uses, spacing, strict):
						break
		# Pass 2: the shuffled cells.
		for c in cands:
			if picked.size() >= want:
				break
			_try_cell(c, bases, uses, spacing, strict)
		if picked.size() >= Cfg.SCATTER_MIN:
			break
		level += 1
	build_ms = (Time.get_ticks_usec() - t0) / 1000.0


## Tries the prefabs of `bases` at cell `c` (least used first). true = a ruin was placed.
@warning_ignore("integer_division")
func _try_cell(c: int, bases: Array, uses: Dictionary, spacing: int, strict: bool) -> bool:
	var sd := seed_used & 0x7fffffff
	var salt: int = Cfg.SCATTER_SALT ^ sd
	var keys: Array[int] = []
	for i in bases.size():
		keys.append((int(uses[bases[i].name]) * 1000 + _hash(c, i, 7, salt) % 1000) * 16 + i)
	keys.sort()
	var cx := c % nx
	var cz := c / nx
	var jr: int = Cfg.SCATTER_JITTER
	for key in keys:
		var i := key % 16
		var base: RefCounted = bases[i]
		var mirror := _hash(c, i, 11, salt) % 2 == 1
		var steps := _hash(c, i, 13, salt) % 4
		var pv := _variant(base, mirror, steps)
		var jx := _hash(c, i, 17, salt) % (2 * jr + 1) - jr
		var jz := _hash(c, i, 19, salt) % (2 * jr + 1) - jr
		var box := Rect2i(cx * cv + cv / 2 - pv.width / 2 + jx, cz * cv + cv / 2 - pv.depth / 2 + jz, pv.width, pv.depth)
		var fy := _fits(box, strict)
		if fy < 0:
			continue
		_mark(box, spacing)
		uses[base.name] = int(uses[base.name]) + 1
		picked.append({"name": base.name, "tag": pv.variant_tag, "pv": pv, "box": box, "floor_y": fy,
				"origin": Vector2i(box.position.x + pv.pivot.x, box.position.y + pv.pivot.y), "mesa": mesa[c], "region": kind[c], "level": level})
		return true
	return false


## Floor height when the ruin box fits (see the header), -1 when not.
@warning_ignore("integer_division")
func _fits(box: Rect2i, strict: bool) -> int:
	if box.position.x < 0 or box.position.y < 0 or box.end.x > nx * cv or box.end.y > nz * cv:
		return -1
	var x_lo := box.position.x / cv
	var z_lo := box.position.y / cv
	var x_hi := (box.end.x - 1) / cv
	var z_hi := (box.end.y - 1) / cv
	if x_lo < 1 or z_lo < 1 or x_hi > nx - 2 or z_hi > nz - 2:
		return -1
	var fy := h[z_lo * nx + x_lo]
	for z in range(z_lo, z_hi + 1):
		for x in range(x_lo, x_hi + 1):
			var i := z * nx + x
			if _elig[i] == 0 or h[i] != fy or _used[i] == 1:
				return -1
	for z in range(z_lo - 1, z_hi + 2):
		for x in range(x_lo - 1, x_hi + 2):
			var i := z * nx + x
			if land[i] == 0 or water[i] == 1:
				return -1
			if strict and h[i] < fy:
				return -1
	return fy


## Marks the cells of `box` plus `spacing` cells around as used.
@warning_ignore("integer_division")
func _mark(box: Rect2i, spacing: int) -> void:
	var x_lo := maxi(box.position.x / cv - spacing, 0)
	var z_lo := maxi(box.position.y / cv - spacing, 0)
	var x_hi := mini((box.end.x - 1) / cv + spacing, nx - 1)
	var z_hi := mini((box.end.y - 1) / cv + spacing, nz - 1)
	for z in range(z_lo, z_hi + 1):
		for x in range(x_lo, x_hi + 1):
			_used[z * nx + x] = 1


func _variant(base: RefCounted, mirror: bool, steps: int) -> RefCounted:
	var key := "%s|%d|%d" % [base.name, steps, 1 if mirror else 0]
	var v: Variant = _variants.get(key)
	if v == null:
		v = base.variant(steps, mirror)
		_variants[key] = v
	return v


## `src` with every 1 grown by `r` cells (square).
func _dilate(src: PackedByteArray, r: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(nx * nz)
	out.fill(0)
	for z in nz:
		for x in nx:
			if src[z * nx + x] == 0:
				continue
			for dz in range(maxi(z - r, 0), mini(z + r, nz - 1) + 1):
				for dx in range(maxi(x - r, 0), mini(x + r, nx - 1) + 1):
					out[dz * nx + dx] = 1
	return out


## Deterministic integer hash of 3 ints + salt, 0 .. 0x7fffffff (same as OverworldStamp._hash).
static func _hash(a: int, b: int, c: int, salt: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ salt) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff
