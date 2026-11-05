extends RefCounted
@warning_ignore_start("integer_division")
## C9 outlying ruins (prompt pack v4 / v4.1): NOT part of the castle, a separate module that can be dropped at any time (toggle CASTLE_OUTER_WALL in
## data/world/overworld_debug_config.gd). Pure logic, no nodes, no class_name. Runs inside the castle wards build (scripts/world/overworld_castle_wards.gd)
## after the castle and before the merge, writing through its column API (dry land only, never on paths, prefabs or castle columns).
## Outlying ruins: WATCHTOWERS lone square towers on flat dry ground next to a road, OUTLYING_DISTANCE cells beyond the castle zone, each with a
## short wall stub, WATCHTOWER_BROKEN of their height gone, never within BONFIRE_CLEAR_TOWERS of a bonfire. The v4 low outer wall is replaced by
## scripts/world/overworld_castle_wall.gd (v4.1 Outer Wall phase). Toggle CASTLE_OUTER_WALL. Tunables in data/world/overworld_castle_cfg.gd.
const Cfg = preload("res://data/world/overworld_castle_cfg.gd")
const STONE := 3
const BUSH := 11
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
var b = null                 # the wards builder (columns, _put, _free, hashes)
var c = null                 # the castle
var cv := 4
var towers: Array[Vector2i] = []   # watchtower origin voxel columns
var wall_voxels := 0
var written := 0
var _taken := {}             # voxel column key -> true (this module's columns)
func build(builder: RefCounted, road_cells: Array) -> void:
	b = builder
	c = builder.c
	cv = c.cell_vox
	_watchtowers(road_cells)
## Cell distance (city block) to the castle zone, by a BFS over the grid out to the largest band needed.
func _zone_dist(limit: int) -> Dictionary:
	var dist := {}
	var q: Array[Vector2i] = []
	var r: Rect2i = c.zone_rect.grow(limit + 1).intersection(Rect2i(0, 0, c.nx, c.nz))
	for iz in range(r.position.y, r.end.y):
		for ix in range(r.position.x, r.end.x):
			if c.zone[iz * c.nx + ix] == 1:
				dist[Vector2i(ix, iz)] = 0
				q.append(Vector2i(ix, iz))
	var qi := 0
	while qi < q.size():
		var p: Vector2i = q[qi]
		qi += 1
		if int(dist[p]) >= limit:
			continue
		for d in DIRS:
			var n: Vector2i = p + d
			if c.in_grid(n) and not dist.has(n):
				dist[n] = int(dist[p]) + 1
				q.append(n)
	return dist
func _flat(cell: Vector2i) -> bool:
	if not c.is_land(cell):
		return false
	var h: int = c.height(cell)
	for d in DIRS:
		var n: Vector2i = cell + d
		if not c.is_land(n) or absi(c.height(n) - h) > 1:
			return false
	return true
func _cell_free(cell: Vector2i) -> bool:
	for vz in range(cell.y * cv, (cell.y + 1) * cv):
		for vx in range(cell.x * cv, (cell.x + 1) * cv):
			var key: int = b._key(vx, vz)
			if not b._free(vx, vz) or b._cols.has(key) or _taken.has(key):
				return false
	return true
# --- outlying watchtowers ---------------------------------------------------------------------------------------------------
func _watchtowers(road_cells: Array) -> void:
	var sc: float = c.spacing_scale
	var lo := roundi(float(Cfg.OUTLYING_DISTANCE.x) * sc)
	var hi := roundi(float(Cfg.OUTLYING_DISTANCE.y) * sc)
	var dist := _zone_dist(hi + 2)
	var road := {}
	for rc: Vector2i in road_cells:
		road[rc] = true
	var cands: Array = []
	var keys: Array = dist.keys()
	keys.sort()
	for cell: Vector2i in keys:
		var dd: int = dist[cell]
		if dd < lo or dd > hi or road.has(cell) or not _flat(cell):
			continue
		var near_road := false
		for d in DIRS:
			if road.has(cell + d) or road.has(cell + d * 2):
				near_road = true
		if near_road:
			cands.append([b._h01(cell.x, cell.y, 601), cell])
	cands.sort_custom(func(p: Array, q: Array) -> bool:
		if p[0] != q[0]:
			return p[0] < q[0]
		return (p[1] as Vector2i) < (q[1] as Vector2i))
	var want: int = Cfg.WATCHTOWERS.x + int(b._h01(c.boss_id, 3, 607) * float(Cfg.WATCHTOWERS.y - Cfg.WATCHTOWERS.x + 1))
	var placed: Array[Vector2i] = []
	for cand: Array in cands:
		if placed.size() >= want:
			break
		var cell: Vector2i = cand[1]
		var far := true
		for p in placed:
			if absi(p.x - cell.x) + absi(p.y - cell.y) < Cfg.WATCHTOWER_SPACING:
				far = false
				break
		if not far or not _cell_free(cell) or _near_bonfire(cell):
			continue
		_tower(cell)
		placed.append(cell)
## A square tower (WATCHTOWER_SIZE, hollow, crenels) in the cell, its top cut by noise to the broken share, rubble at its foot, a wall stub.
func _tower(cell: Vector2i) -> void:
	var s := Cfg.WATCHTOWER_SIZE
	var ox := cell.x * cv + (cv - s) / 2
	var oz := cell.y * cv + (cv - s) / 2
	var g: int = c.height(cell)
	var h: int = Cfg.WATCHTOWER_H.x + int(b._h01(cell.x, cell.y, 611) * float(Cfg.WATCHTOWER_H.y - Cfg.WATCHTOWER_H.x + 1))
	var broken := lerpf(Cfg.WATCHTOWER_BROKEN.x, Cfg.WATCHTOWER_BROKEN.y, b._h01(cell.y, cell.x, 613))
	towers.append(Vector2i(ox, oz))
	var removed := 0
	for dz in s:
		for dx in s:
			var edge := dx == 0 or dz == 0 or dx == s - 1 or dz == s - 1
			var vx := ox + dx
			var vz := oz + dz
			# Each column keeps its own share: a jagged top, one side lower.
			var keep := h - roundi(float(h) * broken * (0.6 + 0.8 * b._h01(vx, vz, 617)))
			keep = clampi(keep, 1, h)
			var top := (g + keep) if edge else g
			for y in range(b._ground(vx, vz), top):
				if b._put(vx, vz, y, STONE):
					written += 1
			if not edge and b._put(vx, vz, g - 1, STONE):
				written += 1
			removed += h - keep
			_taken[b._key(vx, vz)] = true
	# Rubble around the foot (stone, some moss).
	var n := removed / 6
	for k in n:
		var vx := ox - 2 + int(b._h01(ox + k, oz, 619) * float(s + 4))
		var vz := oz - 2 + int(b._h01(ox, oz + k, 623) * float(s + 4))
		var key: int = b._key(vx, vz)
		if _taken.has(key) or not b._free(vx, vz) or b._cols.has(key):
			continue
		if b._put(vx, vz, b._ground(vx, vz), BUSH if k % 4 == 0 else STONE):
			written += 1
		_taken[key] = true
	# Wall stub from the tower along the axis away from the castle.
	var away: Vector2 = Vector2(cell) - (c.centre as Vector2)
	var dir := Vector2i(signi(roundi(away.x)), 0) if absf(away.x) >= absf(away.y) else Vector2i(0, signi(roundi(away.y)))
	if dir == Vector2i.ZERO:
		dir = Vector2i(1, 0)
	var side := Vector2i(dir.y, dir.x)
	var stub_len: int = Cfg.STUB_LEN.x + int(b._h01(cell.x, cell.y, 629) * float(Cfg.STUB_LEN.y - Cfg.STUB_LEN.x + 1))
	var start := Vector2i(ox, oz) + side * (s / 2) + (dir if dir.x + dir.y > 0 else Vector2i.ZERO) * s
	if dir.x + dir.y < 0:
		start += dir
	var sh: int = Cfg.STUB_H.x + int(b._h01(cell.y, cell.x, 631) * float(Cfg.STUB_H.y - Cfg.STUB_H.x + 1))
	for t in stub_len:
		var v: Vector2i = start + dir * t
		var key: int = b._key(v.x, v.y)
		if not b._free(v.x, v.y) or b._cols.has(key) or _taken.has(key):
			break
		# Tapering broken end.
		var top: int = b._ground(v.x, v.y) + maxi(sh - (t * sh) / maxi(stub_len, 1), 1)
		for y in range(b._ground(v.x, v.y), top):
			if b._put(v.x, v.y, y, STONE):
				written += 1
		_taken[key] = true
## v4.1: an outlying ruin never stands within BONFIRE_CLEAR_TOWERS of a bonfire (bonfires from the outer wall plan; none without it).
func _near_bonfire(cell: Vector2i) -> bool:
	if c.wall == null:
		return false
	var clear: float = float(Cfg.BONFIRE_CLEAR_TOWERS) * float(c.spacing_scale) / float(cv) + 1.0
	for r: Rect2i in c.wall.bonfires:
		var dx := maxf(maxf(float(r.position.x - cell.x), float(cell.x - (r.end.x - 1))), 0.0)
		var dz := maxf(maxf(float(r.position.y - cell.y), float(cell.y - (r.end.y - 1))), 0.0)
		if Vector2(dx, dz).length() < clear:
			return true
	return false
